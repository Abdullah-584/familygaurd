-- Function to generate pairing code
CREATE OR REPLACE FUNCTION generate_pairing_code()
RETURNS TEXT
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    code TEXT;
BEGIN
    code := upper(substr(md5(random()::text || clock_timestamp()::text), 1, 8));
    RETURN code;
END;
$$;

-- Function to pair a device (called by Edge Function)
CREATE OR REPLACE FUNCTION pair_device(
    p_pairing_code TEXT,
    p_device_identifier TEXT,
    p_android_version TEXT,
    p_app_version TEXT
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    v_device_id UUID;
BEGIN
    SELECT id INTO v_device_id
    FROM devices
    WHERE pairing_code = p_pairing_code
    AND pairing_code_expires_at > NOW()
    AND enrollment_status = 'pending';
    
    IF v_device_id IS NULL THEN
        RAISE EXCEPTION 'Invalid or expired pairing code';
    END IF;
    
    UPDATE devices
    SET 
        device_identifier = p_device_identifier,
        android_version = p_android_version,
        app_version = p_app_version,
        enrollment_status = 'active',
        pairing_code = NULL,
        pairing_code_expires_at = NULL,
        is_online = TRUE,
        last_seen_at = NOW(),
        updated_at = NOW()
    WHERE id = v_device_id;
    
    RETURN v_device_id;
END;
$$;

-- Function to sync usage records (called by Edge Function)
CREATE OR REPLACE FUNCTION sync_usage_records(
    p_device_id UUID,
    p_records JSONB
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    record JSONB;
BEGIN
    FOR record IN SELECT * FROM jsonb_array_elements(p_records)
    LOOP
        INSERT INTO usage_records (device_id, package_name, usage_date, duration_minutes, launch_count)
        VALUES (
            p_device_id,
            record->>'package_name',
            (record->>'usage_date')::DATE,
            (record->>'duration_minutes')::INTEGER,
            (record->>'launch_count')::INTEGER
        )
        ON CONFLICT (device_id, package_name, usage_date)
        DO UPDATE SET
            duration_minutes = EXCLUDED.duration_minutes,
            launch_count = EXCLUDED.launch_count,
            updated_at = NOW();
    END LOOP;
END;
$$;

-- Function to sync installed apps
CREATE OR REPLACE FUNCTION sync_installed_apps(
    p_device_id UUID,
    p_apps JSONB
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    app JSONB;
BEGIN
    FOR app IN SELECT * FROM jsonb_array_elements(p_apps)
    LOOP
        INSERT INTO installed_apps (device_id, package_name, app_name, app_icon_url, category, is_system_app)
        VALUES (
            p_device_id,
            app->>'package_name',
            app->>'app_name',
            app->>'app_icon_url',
            COALESCE(app->>'category', 'other'),
            COALESCE((app->>'is_system_app')::BOOLEAN, FALSE)
        )
        ON CONFLICT (device_id, package_name)
        DO UPDATE SET
            app_name = EXCLUDED.app_name,
            app_icon_url = EXCLUDED.app_icon_url,
            category = EXCLUDED.category,
            last_synced_at = NOW();
    END LOOP;
END;
$$;

-- Function to update device online status
CREATE OR REPLACE FUNCTION update_device_online_status()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$;

CREATE TRIGGER update_device_online_status_trigger
    BEFORE UPDATE ON devices
    FOR EACH ROW
    EXECUTE FUNCTION update_device_online_status();

-- Function to auto-create a profile row when a new user signs up
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
    INSERT INTO profiles (id, email, role, display_name)
    VALUES (
        NEW.id,
        COALESCE(NEW.email, ''),
        COALESCE(NEW.raw_user_meta_data->>'role', 'parent'),
        COALESCE(NEW.raw_user_meta_data->>'display_name', split_part(COALESCE(NEW.email, ''), '@', 1))
    )
    ON CONFLICT (id) DO NOTHING;
    RETURN NEW;
END;
$$;

CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW
    EXECUTE FUNCTION handle_new_user();

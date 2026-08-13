-- Enable RLS on all tables
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE devices ENABLE ROW LEVEL SECURITY;
ALTER TABLE installed_apps ENABLE ROW LEVEL SECURITY;
ALTER TABLE app_restrictions ENABLE ROW LEVEL SECURITY;
ALTER TABLE schedules ENABLE ROW LEVEL SECURITY;
ALTER TABLE schedule_apps ENABLE ROW LEVEL SECURITY;
ALTER TABLE usage_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE commands ENABLE ROW LEVEL SECURITY;
ALTER TABLE access_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE focus_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE focus_allowed_apps ENABLE ROW LEVEL SECURITY;

-- ---------------------------------------------------------------------------
-- Device identity helper
--
-- The child app runs WITHOUT a user account (it uses the anon key). It
-- identifies itself with the `x-device-id` request header, whose value is the
-- device's `device_identifier` assigned during pairing. Every policy below
-- that grants the child access matches against this header so a device can
-- only ever see or modify its own family's data.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.request_device_id()
RETURNS TEXT
LANGUAGE sql
STABLE
AS $$
  SELECT NULLIF(current_setting('request.headers', true)::json->>'x-device-id', '')
$$;

-- Profiles: parent can read own, child can read own, service_role full access
DROP POLICY IF EXISTS "profiles_self_access" ON profiles;
CREATE POLICY "profiles_self_access" ON profiles
    FOR ALL USING (auth.uid() = id);

-- ---------------------------------------------------------------------------
-- DEVICES
-- ---------------------------------------------------------------------------
-- Parent can CRUD own devices
DROP POLICY IF EXISTS "devices_parent_access" ON devices;
CREATE POLICY "devices_parent_access" ON devices
    FOR ALL USING (auth.uid() = parent_id);

-- Child device can read its own record via x-device-id header
DROP POLICY IF EXISTS "devices_child_read" ON devices;
CREATE POLICY "devices_child_read" ON devices
    FOR SELECT USING (device_identifier = public.request_device_id());

-- Child device can update its own record (online status, heartbeat, version)
DROP POLICY IF EXISTS "devices_child_update" ON devices;
CREATE POLICY "devices_child_update" ON devices
    FOR UPDATE USING (device_identifier = public.request_device_id())
    WITH CHECK (device_identifier = public.request_device_id());

-- ---------------------------------------------------------------------------
-- INSTALLED APPS
-- ---------------------------------------------------------------------------
-- Parent can manage
DROP POLICY IF EXISTS "installed_apps_parent_access" ON installed_apps;
CREATE POLICY "installed_apps_parent_access" ON installed_apps
    FOR ALL USING (
        EXISTS (
            SELECT 1 FROM devices WHERE id = installed_apps.device_id AND parent_id = auth.uid()
        )
    );

-- Child device can read and write its own
DROP POLICY IF EXISTS "installed_apps_child_access" ON installed_apps;
CREATE POLICY "installed_apps_child_access" ON installed_apps
    FOR ALL USING (
        EXISTS (
            SELECT 1 FROM devices WHERE id = installed_apps.device_id
            AND device_identifier = public.request_device_id()
        )
    );

-- ---------------------------------------------------------------------------
-- APP RESTRICTIONS
-- ---------------------------------------------------------------------------
-- Parent manages
DROP POLICY IF EXISTS "app_restrictions_parent_access" ON app_restrictions;
CREATE POLICY "app_restrictions_parent_access" ON app_restrictions
    FOR ALL USING (
        EXISTS (
            SELECT 1 FROM devices WHERE id = app_restrictions.device_id AND parent_id = auth.uid()
        )
    );

-- Child device reads only its own restrictions
DROP POLICY IF EXISTS "app_restrictions_child_read" ON app_restrictions;
CREATE POLICY "app_restrictions_child_read" ON app_restrictions
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM devices WHERE id = app_restrictions.device_id
            AND device_identifier = public.request_device_id()
        )
    );

-- ---------------------------------------------------------------------------
-- SCHEDULES
-- ---------------------------------------------------------------------------
-- Parent manages
DROP POLICY IF EXISTS "schedules_parent_access" ON schedules;
CREATE POLICY "schedules_parent_access" ON schedules
    FOR ALL USING (
        EXISTS (
            SELECT 1 FROM devices WHERE id = schedules.device_id AND parent_id = auth.uid()
        )
    );

-- Child device reads its own schedules
DROP POLICY IF EXISTS "schedules_child_read" ON schedules;
CREATE POLICY "schedules_child_read" ON schedules
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM devices WHERE id = schedules.device_id
            AND device_identifier = public.request_device_id()
        )
    );

-- Schedule apps: parent manages
DROP POLICY IF EXISTS "schedule_apps_parent_access" ON schedule_apps;
CREATE POLICY "schedule_apps_parent_access" ON schedule_apps
    FOR ALL USING (
        EXISTS (
            SELECT 1 FROM schedules JOIN devices ON schedules.device_id = devices.id
            WHERE schedule_apps.schedule_id = schedules.id AND devices.parent_id = auth.uid()
        )
    );

-- Schedule apps: child device reads its own
DROP POLICY IF EXISTS "schedule_apps_child_read" ON schedule_apps;
CREATE POLICY "schedule_apps_child_read" ON schedule_apps
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM schedules JOIN devices ON schedules.device_id = devices.id
            WHERE schedule_apps.schedule_id = schedules.id
            AND devices.device_identifier = public.request_device_id()
        )
    );

-- ---------------------------------------------------------------------------
-- USAGE RECORDS
-- ---------------------------------------------------------------------------
-- Parent reads
DROP POLICY IF EXISTS "usage_records_parent_read" ON usage_records;
CREATE POLICY "usage_records_parent_read" ON usage_records
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM devices WHERE id = usage_records.device_id AND parent_id = auth.uid()
        )
    );

-- Child device writes its own usage records
DROP POLICY IF EXISTS "usage_records_child_write" ON usage_records;
CREATE POLICY "usage_records_child_write" ON usage_records
    FOR INSERT WITH CHECK (
        EXISTS (
            SELECT 1 FROM devices WHERE id = usage_records.device_id
            AND device_identifier = public.request_device_id()
        )
    );
DROP POLICY IF EXISTS "usage_records_child_update" ON usage_records;
CREATE POLICY "usage_records_child_update" ON usage_records
    FOR UPDATE USING (
        EXISTS (
            SELECT 1 FROM devices WHERE id = usage_records.device_id
            AND device_identifier = public.request_device_id()
        )
    );

-- ---------------------------------------------------------------------------
-- COMMANDS
-- ---------------------------------------------------------------------------
-- Parent creates commands
DROP POLICY IF EXISTS "commands_parent_insert" ON commands;
CREATE POLICY "commands_parent_insert" ON commands
    FOR INSERT WITH CHECK (
        auth.uid() = parent_id
    );
DROP POLICY IF EXISTS "commands_parent_read" ON commands;
CREATE POLICY "commands_parent_read" ON commands
    FOR SELECT USING (
        auth.uid() = parent_id OR
        EXISTS (
            SELECT 1 FROM devices WHERE id = commands.device_id AND parent_id = auth.uid()
        )
    );

-- Child device reads and updates only its own commands
DROP POLICY IF EXISTS "commands_child_read" ON commands;
CREATE POLICY "commands_child_read" ON commands
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM devices WHERE id = commands.device_id
            AND device_identifier = public.request_device_id()
        )
    );
DROP POLICY IF EXISTS "commands_child_update" ON commands;
CREATE POLICY "commands_child_update" ON commands
    FOR UPDATE USING (
        EXISTS (
            SELECT 1 FROM devices WHERE id = commands.device_id
            AND device_identifier = public.request_device_id()
        )
    );

-- ---------------------------------------------------------------------------
-- ACCESS REQUESTS
-- ---------------------------------------------------------------------------
-- Child device creates and reads its own requests
DROP POLICY IF EXISTS "access_requests_child_insert" ON access_requests;
CREATE POLICY "access_requests_child_insert" ON access_requests
    FOR INSERT WITH CHECK (
        EXISTS (
            SELECT 1 FROM devices WHERE id = access_requests.device_id
            AND device_identifier = public.request_device_id()
        )
    );
DROP POLICY IF EXISTS "access_requests_child_read" ON access_requests;
CREATE POLICY "access_requests_child_read" ON access_requests
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM devices WHERE id = access_requests.device_id
            AND device_identifier = public.request_device_id()
        )
    );

-- Parent manages requests for their devices
DROP POLICY IF EXISTS "access_requests_parent_all" ON access_requests;
CREATE POLICY "access_requests_parent_all" ON access_requests
    FOR ALL USING (
        EXISTS (SELECT 1 FROM devices WHERE id = access_requests.device_id AND parent_id = auth.uid())
    );

-- ---------------------------------------------------------------------------
-- NOTIFICATIONS
-- ---------------------------------------------------------------------------
-- Parent only
DROP POLICY IF EXISTS "notifications_parent_access" ON notifications;
CREATE POLICY "notifications_parent_access" ON notifications
    FOR ALL USING (auth.uid() = parent_id);

-- ---------------------------------------------------------------------------
-- AUDIT LOGS
-- ---------------------------------------------------------------------------
-- Parent reads
DROP POLICY IF EXISTS "audit_logs_parent_read" ON audit_logs;
CREATE POLICY "audit_logs_parent_read" ON audit_logs
    FOR SELECT USING (
        EXISTS (SELECT 1 FROM devices WHERE id = audit_logs.device_id AND parent_id = auth.uid())
    );

-- Child device writes its own audit events
DROP POLICY IF EXISTS "audit_logs_child_insert" ON audit_logs;
CREATE POLICY "audit_logs_child_insert" ON audit_logs
    FOR INSERT WITH CHECK (
        EXISTS (
            SELECT 1 FROM devices WHERE id = audit_logs.device_id
            AND device_identifier = public.request_device_id()
        )
    );

-- ---------------------------------------------------------------------------
-- FOCUS SESSIONS
-- ---------------------------------------------------------------------------
-- Parent manages
DROP POLICY IF EXISTS "focus_sessions_parent_all" ON focus_sessions;
CREATE POLICY "focus_sessions_parent_all" ON focus_sessions
    FOR ALL USING (
        EXISTS (SELECT 1 FROM devices WHERE id = focus_sessions.device_id AND parent_id = auth.uid())
    );

-- Child device reads its own sessions
DROP POLICY IF EXISTS "focus_sessions_child_read" ON focus_sessions;
CREATE POLICY "focus_sessions_child_read" ON focus_sessions
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM devices WHERE id = focus_sessions.device_id
            AND device_identifier = public.request_device_id()
        )
    );

-- Focus allowed apps: parent manages
DROP POLICY IF EXISTS "focus_allowed_apps_parent_all" ON focus_allowed_apps;
CREATE POLICY "focus_allowed_apps_parent_all" ON focus_allowed_apps
    FOR ALL USING (
        EXISTS (
            SELECT 1 FROM focus_sessions JOIN devices ON focus_sessions.device_id = devices.id
            WHERE focus_allowed_apps.session_id = focus_sessions.id AND devices.parent_id = auth.uid()
        )
    );

-- Focus allowed apps: child device reads its own
DROP POLICY IF EXISTS "focus_allowed_apps_child_read" ON focus_allowed_apps;
CREATE POLICY "focus_allowed_apps_child_read" ON focus_allowed_apps
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM focus_sessions JOIN devices ON focus_sessions.device_id = devices.id
            WHERE focus_allowed_apps.session_id = focus_sessions.id
            AND devices.device_identifier = public.request_device_id()
        )
    );

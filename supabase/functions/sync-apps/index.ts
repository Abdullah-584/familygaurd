import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.0";

interface AppInfo {
  package_name: string;
  app_name: string;
  category?: string;
  is_system_app?: boolean;
}

serve(async (req) => {
  try {
    const supabaseClient = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "",
    );

    const { device_id, apps }: { device_id: string; apps: AppInfo[] } = await req.json();

    if (!device_id || !apps || !Array.isArray(apps)) {
      return new Response(
        JSON.stringify({ error: "Missing required fields" }),
        { status: 400, headers: { "Content-Type": "application/json" } },
      );
    }

    // Verify device exists
    const { data: device } = await supabaseClient
      .from("devices")
      .select("id")
      .eq("id", device_id)
      .single();

    if (!device) {
      return new Response(
        JSON.stringify({ error: "Device not found" }),
        { status: 404, headers: { "Content-Type": "application/json" } },
      );
    }

    // Upsert all apps
    for (const app of apps) {
      const { error } = await supabaseClient.from("installed_apps").upsert(
        {
          device_id,
          package_name: app.package_name,
          app_name: app.app_name,
          category: app.category ?? "other",
          is_system_app: app.is_system_app ?? false,
          last_synced_at: new Date().toISOString(),
        },
        { onConflict: "device_id, package_name" },
      );

      if (error) {
        console.error(`Failed to sync app ${app.package_name}:`, error);
      }
    }

    return new Response(
      JSON.stringify({ success: true, apps_synced: apps.length }),
      { status: 200, headers: { "Content-Type": "application/json" } },
    );
  } catch (error) {
    return new Response(
      JSON.stringify({ error: "Internal server error" }),
      { status: 500, headers: { "Content-Type": "application/json" } },
    );
  }
});

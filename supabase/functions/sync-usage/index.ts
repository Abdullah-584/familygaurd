import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.0";

interface UsageRecord {
  package_name: string;
  usage_date: string;
  duration_minutes: number;
  launch_count: number;
}

serve(async (req) => {
  try {
    const supabaseClient = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "",
    );

    const { device_id, records }: { device_id: string; records: UsageRecord[] } = await req.json();

    if (!device_id || !records || !Array.isArray(records)) {
      return new Response(
        JSON.stringify({ error: "Missing required fields" }),
        { status: 400, headers: { "Content-Type": "application/json" } },
      );
    }

    // Verify device exists
    const { data: device } = await supabaseClient
      .from("devices")
      .select("id, parent_id")
      .eq("id", device_id)
      .single();

    if (!device) {
      return new Response(
        JSON.stringify({ error: "Device not found" }),
        { status: 404, headers: { "Content-Type": "application/json" } },
      );
    }

    // Upsert all usage records
    for (const record of records) {
      const { error } = await supabaseClient.from("usage_records").upsert(
        {
          device_id,
          package_name: record.package_name,
          usage_date: record.usage_date,
          duration_minutes: record.duration_minutes,
          launch_count: record.launch_count,
        },
        { onConflict: "device_id, package_name, usage_date" },
      );

      if (error) {
        console.error(`Failed to sync usage for ${record.package_name}:`, error);
      }
    }

    // Update device online status
    await supabaseClient
      .from("devices")
      .update({
        is_online: true,
        last_seen_at: new Date().toISOString(),
      })
      .eq("id", device_id);

    return new Response(
      JSON.stringify({ success: true, records_synced: records.length }),
      { status: 200, headers: { "Content-Type": "application/json" } },
    );
  } catch (error) {
    return new Response(
      JSON.stringify({ error: "Internal server error" }),
      { status: 500, headers: { "Content-Type": "application/json" } },
    );
  }
});

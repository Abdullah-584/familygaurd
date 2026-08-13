import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.0";

serve(async (req) => {
  try {
    const supabaseClient = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "",
    );

    const { device_id, parent_id, command_type, payload } = await req.json();

    if (!device_id || !parent_id || !command_type) {
      return new Response(
        JSON.stringify({ error: "Missing required fields" }),
        { status: 400, headers: { "Content-Type": "application/json" } },
      );
    }

    // Verify parent owns this device
    const { data: device } = await supabaseClient
      .from("devices")
      .select("id, parent_id")
      .eq("id", device_id)
      .eq("parent_id", parent_id)
      .single();

    if (!device) {
      return new Response(
        JSON.stringify({ error: "Device not found or access denied" }),
        { status: 403, headers: { "Content-Type": "application/json" } },
      );
    }

    // Validate command type
    const validCommands = [
      "SYNC_CONFIG", "BLOCK_APP", "UNBLOCK_APP", "UPDATE_APP_LIMIT",
      "ACTIVATE_FOCUS_MODE", "DEACTIVATE_FOCUS_MODE",
      "UPDATE_SCHEDULE", "ALLOW_TEMPORARY_ACCESS",
      "LOCK_DEVICE",
    ];

    if (!validCommands.includes(command_type)) {
      return new Response(
        JSON.stringify({ error: "Invalid command type" }),
        { status: 400, headers: { "Content-Type": "application/json" } },
      );
    }

    // Create the command
    const { data: command, error } = await supabaseClient
      .from("commands")
      .insert({
        device_id,
        parent_id,
        command_type,
        payload: payload ?? {},
        status: "PENDING",
      })
      .select()
      .single();

    if (error) {
      return new Response(
        JSON.stringify({ error: "Failed to create command" }),
        { status: 500, headers: { "Content-Type": "application/json" } },
      );
    }

    return new Response(
      JSON.stringify({ success: true, command }),
      { status: 200, headers: { "Content-Type": "application/json" } },
    );
  } catch (error) {
    return new Response(
      JSON.stringify({ error: "Internal server error" }),
      { status: 500, headers: { "Content-Type": "application/json" } },
    );
  }
});

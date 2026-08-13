import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.0";

serve(async (req) => {
  try {
    const supabaseClient = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "",
    );

    const { device_id } = await req.json();

    if (!device_id) {
      return new Response(
        JSON.stringify({ error: "Missing device_id" }),
        { status: 400, headers: { "Content-Type": "application/json" } },
      );
    }

    // Get all pending commands for this device
    const { data: commands, error } = await supabaseClient
      .from("commands")
      .select("*")
      .eq("device_id", device_id)
      .eq("status", "PENDING")
      .order("created_at", { ascending: true });

    if (error) {
      return new Response(
        JSON.stringify({ error: "Failed to fetch commands" }),
        { status: 500, headers: { "Content-Type": "application/json" } },
      );
    }

    return new Response(
      JSON.stringify({ success: true, commands: commands ?? [] }),
      { status: 200, headers: { "Content-Type": "application/json" } },
    );
  } catch (error) {
    return new Response(
      JSON.stringify({ error: "Internal server error" }),
      { status: 500, headers: { "Content-Type": "application/json" } },
    );
  }
});

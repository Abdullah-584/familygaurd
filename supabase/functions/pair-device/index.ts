import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.0";

interface PairDeviceRequest {
  pairing_code: string;
  device_identifier: string;
  android_version?: string;
  app_version?: string;
  device_name?: string;
}

serve(async (req) => {
  try {
    const supabaseClient = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "",
    );

    const body: PairDeviceRequest = await req.json();

    // Validate request
    if (!body.pairing_code || !body.device_identifier) {
      return new Response(
        JSON.stringify({ error: "Missing required fields: pairing_code, device_identifier" }),
        { status: 400, headers: { "Content-Type": "application/json" } },
      );
    }

    // Find device with valid pairing code
    const { data: device, error: findError } = await supabaseClient
      .from("devices")
      .select("*")
      .eq("pairing_code", body.pairing_code.toUpperCase())
      .gt("pairing_code_expires_at", new Date().toISOString())
      .eq("enrollment_status", "pending")
      .single();

    if (findError || !device) {
      return new Response(
        JSON.stringify({ error: "Invalid or expired pairing code" }),
        { status: 401, headers: { "Content-Type": "application/json" } },
      );
    }

    // Pair the device
    const { data: updatedDevice, error: updateError } = await supabaseClient
      .from("devices")
      .update({
        device_identifier: body.device_identifier,
        android_version: body.android_version ?? null,
        app_version: body.app_version ?? null,
        enrollment_status: "active",
        pairing_code: null,
        pairing_code_expires_at: null,
        is_online: true,
        last_seen_at: new Date().toISOString(),
        device_name: body.device_name ?? device.device_name,
      })
      .eq("id", device.id)
      .select()
      .single();

    if (updateError) {
      return new Response(
        JSON.stringify({ error: "Failed to pair device" }),
        { status: 500, headers: { "Content-Type": "application/json" } },
      );
    }

    // Create notification for parent
    await supabaseClient.from("notifications").insert({
      parent_id: device.parent_id,
      device_id: device.id,
      type: "device_enrolled",
      title: "Device Enrolled",
      message: `${updatedDevice.device_name} has been successfully enrolled.`,
    });

    // Log audit event
    await supabaseClient.from("audit_logs").insert({
      device_id: device.id,
      event_type: "device_paired",
      metadata: {
        action: "pair",
        timestamp: new Date().toISOString(),
      },
    });

    return new Response(
      JSON.stringify({
        success: true,
        device: {
          id: updatedDevice.id,
          parent_id: updatedDevice.parent_id,
          device_name: updatedDevice.device_name,
          enrollment_status: updatedDevice.enrollment_status,
        },
      }),
      { status: 200, headers: { "Content-Type": "application/json" } },
    );
  } catch (error) {
    return new Response(
      JSON.stringify({ error: "Internal server error" }),
      { status: 500, headers: { "Content-Type": "application/json" } },
    );
  }
});

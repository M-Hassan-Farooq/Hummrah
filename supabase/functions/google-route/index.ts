import { serve } from "https://deno.land/std@0.224.0/http/server.ts";

const json = (status: number, body: Record<string, unknown>) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });

serve(async (request) => {
  if (request.method !== "POST") return json(405, { error: "Method not allowed" });
  try {
    const body = await request.json();
    const { from, to, origin: pickedOrigin, destination: pickedDestination } = body;
    const apiKey = Deno.env.get("GOOGLE_MAPS_SERVER_API_KEY");
    if (!apiKey) return json(500, { error: "Google Maps route service is not configured." });

    const reverseGeocode = async (point: { latitude: number; longitude: number }) => {
      const url = new URL("https://maps.googleapis.com/maps/api/geocode/json");
      url.searchParams.set("latlng", `${point.latitude},${point.longitude}`);
      url.searchParams.set("key", apiKey);
      const response = await fetch(url);
      const data = await response.json();
      const label = data.results?.[0]?.formatted_address as string | undefined;
      if (!response.ok || data.status !== "OK" || !label) {
        const status = data.status ?? `HTTP ${response.status}`;
        const reason = data.error_message ? `: ${data.error_message}` : "";
        throw new Error(`Google reverse geocoding returned ${status}${reason}`);
      }
      return label;
    };

    if (body.action === "reverse-geocode") {
      const point = body.point;
      if (typeof point?.latitude !== "number" || typeof point?.longitude !== "number") {
        return json(400, { error: "A valid map location is required." });
      }
      return json(200, { label: await reverseGeocode(point) });
    }

    if (typeof from !== "string" || typeof to !== "string" || !from.trim() || !to.trim()) {
      return json(400, { error: "Origin and destination are required." });
    }

    const geocode = async (address: string) => {
      const url = new URL("https://maps.googleapis.com/maps/api/geocode/json");
      url.searchParams.set("address", address);
      url.searchParams.set("key", apiKey);
      const response = await fetch(url);
      const data = await response.json();
      const location = data.results?.[0]?.geometry?.location;
      if (!response.ok || data.status !== "OK" || !location) {
        const status = data.status ?? `HTTP ${response.status}`;
        const reason = data.error_message ? `: ${data.error_message}` : "";
        if (status !== "ZERO_RESULTS") {
          throw new Error(`Google Geocoding API returned ${status}${reason}`);
        }
        throw new Error(`No Google Maps result for "${address}". Try adding the country or a more specific area.`);
      }
      return { latitude: location.lat, longitude: location.lng };
    };

    const origin = pickedOrigin?.latitude != null && pickedOrigin?.longitude != null
      ? { latitude: Number(pickedOrigin.latitude), longitude: Number(pickedOrigin.longitude) }
      : await geocode(from);
    const destination = pickedDestination?.latitude != null && pickedDestination?.longitude != null
      ? { latitude: Number(pickedDestination.latitude), longitude: Number(pickedDestination.longitude) }
      : await geocode(to);
    const routeResponse = await fetch("https://routes.googleapis.com/directions/v2:computeRoutes", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "X-Goog-Api-Key": apiKey,
        "X-Goog-FieldMask": "routes.polyline.encodedPolyline,routes.distanceMeters",
      },
      body: JSON.stringify({
        origin: { location: { latLng: { latitude: origin.latitude, longitude: origin.longitude } } },
        destination: { location: { latLng: { latitude: destination.latitude, longitude: destination.longitude } } },
        travelMode: "DRIVE",
        routingPreference: "TRAFFIC_UNAWARE",
      }),
    });
    const routeData = await routeResponse.json();
    const route = routeData.routes?.[0];
    if (!routeResponse.ok || !route?.polyline?.encodedPolyline) {
      return json(502, { error: "Google could not calculate this route." });
    }
    return json(200, {
      encoded_polyline: route.polyline.encodedPolyline,
      distance_meters: route.distanceMeters ?? 0,
      from_label: pickedOrigin ? await reverseGeocode(origin) : undefined,
      to_label: pickedDestination ? await reverseGeocode(destination) : undefined,
    });
  } catch (error) {
    return json(400, { error: error instanceof Error ? error.message : "Route calculation failed." });
  }
});

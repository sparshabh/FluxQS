#!/usr/bin/env python3
import json, sys, urllib.parse, urllib.request
from datetime import datetime

city = sys.argv[1] if len(sys.argv) > 1 else "Bharatpur"
tz = sys.argv[2] if len(sys.argv) > 2 else "Asia/Kathmandu"
unit = (sys.argv[3] if len(sys.argv) > 3 else "C").upper()

geo_url = "https://geocoding-api.open-meteo.com/v1/search?count=1&name=" + urllib.parse.quote(city)
geo = json.loads(urllib.request.urlopen(geo_url, timeout=6).read().decode())
results = geo.get("results") or []
if not results:
    raise SystemExit(1)

r = results[0]
temp_unit = "fahrenheit" if unit == "F" else "celsius"
wind_unit = "mph" if unit == "F" else "ms"

forecast_url = (
    f"https://api.open-meteo.com/v1/forecast"
    f"?latitude={r['latitude']}&longitude={r['longitude']}"
    f"&current=temperature_2m,relative_humidity_2m,precipitation_probability,weather_code,wind_speed_10m,visibility,is_day"
    f"&daily=sunrise,sunset"
    f"&temperature_unit={temp_unit}"
    f"&wind_speed_unit={wind_unit}"
    f"&timezone={urllib.parse.quote(tz)}"
)
payload = json.loads(urllib.request.urlopen(forecast_url, timeout=6).read().decode())
cur = payload.get("current") or {}
daily = payload.get("daily") or {}

def fmt_ampm(iso_str):
    if not iso_str:
        return "--:--"
    try:
        dt = datetime.fromisoformat(iso_str)
        return dt.strftime("%I:%M %p").lstrip("0")
    except Exception:
        return iso_str[-5:]

vis_m = cur.get("visibility")
vis_km = f"{vis_m / 1000.0:.1f} km" if isinstance(vis_m, (int, float)) else "--"

wind_val = cur.get("wind_speed_10m")
wind_suffix = "mph" if unit == "F" else "m/s"
wind_str = f"{wind_val:.2f} {wind_suffix}" if isinstance(wind_val, (int, float)) else "--"

humidity = cur.get("relative_humidity_2m")
precip = cur.get("precipitation_probability")
sunrises = daily.get("sunrise") or []
sunsets = daily.get("sunset") or []

print(json.dumps({
    "temp": round(cur.get("temperature_2m", 0)),
    "code": int(cur.get("weather_code", 2)),
    "is_day": int(cur.get("is_day", 1)),
    "humidity": f"{round(humidity)}%" if isinstance(humidity, (int, float)) else "--",
    "precip": f"{round(precip)}%" if isinstance(precip, (int, float)) else "--",
    "wind": wind_str,
    "visibility": vis_km,
    "sunrise": fmt_ampm(sunrises[0] if sunrises else ""),
    "sunset": fmt_ampm(sunsets[0] if sunsets else ""),
}))

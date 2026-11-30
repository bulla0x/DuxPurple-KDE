#!/usr/bin/env python3
"""Weather line for fastfetch, powered by OpenWeather.

The city name is never shown by default, whether the location comes from the
machine's public IP (via ipinfo.io) or from a manual city. To pin a city
manually, pass it as an argument from config.jsonc, export FASTFETCH_CITY, or
put the name in city.txt next to this script. Small towns missing from
OpenWeather's city list can be mapped in CITIES below or given as "Name:lat,lon".
Set FASTFETCH_SHOW_CITY=1 only if you explicitly want the label in the output.

Needs an OpenWeather API key, either exported or in api-key.txt next to this
script (both are gitignored / user-local). Replace the placeholder text in
api-key.txt / city.txt with your own values to enable the pinned city:

    export OPENWEATHER_API_KEY=your_key_here
    # or: echo your_key_here > ~/.config/fastfetch/api-key.txt
"""

import json
import os
import pathlib
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

IPINFO_URL = "https://ipinfo.io/json"
OPENWEATHER_URL = "https://api.openweathermap.org/data/2.5/weather"
CITY_FILE = pathlib.Path(__file__).with_name("city.txt")
KEY_FILE = pathlib.Path(__file__).with_name("api-key.txt")
CACHE_FILE = (pathlib.Path(os.environ.get("XDG_CACHE_HOME", "~/.cache")).expanduser()
              / "dux-purple" / "weather.json")
CACHE_TTL = 600  # seconds; fastfetch should not hit the network on every shell
PLACEHOLDER_KEY = "enter your openweather api key here"
PLACEHOLDER_CITY = "enter your city name here"

# Cities OpenWeather can't look up by name: label -> coordinates.
# Add your own here, or use the "Name:lat,lon" form in city.txt.
CITIES = {}


def api_key() -> str:
    key = os.environ.get("OPENWEATHER_API_KEY", "").strip()
    if key:
        return key
    try:
        key = KEY_FILE.read_text(encoding="utf-8").strip()
    except OSError:
        return ""
    return "" if key.lower() == PLACEHOLDER_KEY else key


def fetch(url: str, timeout: float) -> dict:
    request = urllib.request.Request(url, headers={"User-Agent": "fastfetch-openweather/1.0"})
    with urllib.request.urlopen(request, timeout=timeout) as response:
        return json.load(response)


def cached_result(location: str) -> str | None:
    try:
        data = json.loads(CACHE_FILE.read_text(encoding="utf-8"))
        if (data.get("location") == location
                and time.time() - data.get("time", 0) < CACHE_TTL):
            text = data.get("text")
            if isinstance(text, str):
                return text
    except (OSError, ValueError, TypeError):
        pass
    return None


def remember(location: str, text: str) -> None:
    try:
        CACHE_FILE.parent.mkdir(parents=True, exist_ok=True)
        CACHE_FILE.write_text(json.dumps({"location": location, "time": time.time(),
                                          "text": text}), encoding="utf-8")
    except OSError:
        pass


def manual_city() -> str:
    city = " ".join(sys.argv[1:]).strip()
    if city.upper() in {"YOUR_CITY", "CITY", "CITY_NAME", PLACEHOLDER_CITY.upper()}:
        city = ""  # keep placeholder text harmless until it's replaced
    if not city:
        city = os.environ.get("FASTFETCH_CITY", "").strip()
    if not city:
        try:
            city = CITY_FILE.read_text(encoding="utf-8").strip()
        except OSError:
            pass
    if city.lower() == PLACEHOLDER_CITY:
        city = ""
    return city


def resolve_city(city: str) -> tuple[str, dict]:
    """Return the display label and OpenWeather location params for a manual city."""
    if city.lower() in CITIES:
        label, lat, lon = CITIES[city.lower()]
        return label, {"lat": lat, "lon": lon}
    if ":" in city:
        label, _, coords = city.partition(":")
        lat, _, lon = coords.partition(",")
        if lat.strip() and lon.strip():
            return label.strip(), {"lat": lat.strip(), "lon": lon.strip()}
    return city, {"q": city}


def main() -> None:
    key = api_key()
    if not key:
        print("set OPENWEATHER_API_KEY")
        return

    city = manual_city()
    location = city or "ip"
    hit = cached_result(location)
    if hit:
        print(hit)
        return

    try:
        if city:
            label, location = resolve_city(city)
        else:
            label = ""
            geo = fetch(IPINFO_URL, 3)
            lat, lon = (part.strip() for part in geo["loc"].split(",", 1))
            location = {"lat": lat, "lon": lon}

        params = {**location, "units": "metric", "appid": key}
        weather = fetch(f"{OPENWEATHER_URL}?{urllib.parse.urlencode(params)}", 4)
        temp = weather["main"]["temp"]
        description = weather["weather"][0]["description"]
        output = f"{temp:g}°C - {description.capitalize()}"
        if label and os.environ.get("FASTFETCH_SHOW_CITY", "").lower() in {"1", "true", "yes"}:
            output += f" ({label})"
        remember(location, output)
        print(output)
    except urllib.error.HTTPError as error:
        try:
            message = json.load(error)["message"]
        except (ValueError, KeyError, TypeError):
            message = f"unavailable ({error.code})"
        print(message)
    except Exception:
        print("unavailable")


if __name__ == "__main__":
    main()

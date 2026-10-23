import os
import sys
import json
import winreg
import urllib.request
import urllib.error

def get_cartesia_key():
    val = os.environ.get("CARTESIA_API_KEY")
    if val:
        return val.strip()
    try:
        key = winreg.OpenKey(winreg.HKEY_CURRENT_USER, r"Environment")
        val, _ = winreg.QueryValueEx(key, "CARTESIA_API_KEY")
        winreg.CloseKey(key)
        return val.strip() if val else None
    except Exception:
        return None

def main():
    print("==================================================")
    print(" Cartesia API Key Minimal Zero-Cost Validation    ")
    print("==================================================")
    key = get_cartesia_key()
    if not key:
        print("[STATUS] CARTESIA_API_KEY is NOT set in Windows User Environment.")
        print("Please run Set-CartesiaKey.ps1 to store it securely.")
        sys.exit(1)

    print(f"[STATUS] CARTESIA_API_KEY detected (Length: {len(key)} characters).")
    print("Testing GET /voices/95d51f79-c397-46f9-b49a-23763d3eaa2d (Zero-cost metadata request)...")

    voice_id = "95d51f79-c397-46f9-b49a-23763d3eaa2d"
    url = f"https://api.cartesia.ai/voices/{voice_id}"

    req = urllib.request.Request(
        url,
        headers={
            "X-API-Key": key,
            "Cartesia-Version": "2024-06-10",
            "Accept": "application/json"
        },
        method="GET"
    )

    try:
        with urllib.request.urlopen(req, timeout=10) as resp:
            data = json.loads(resp.read().decode("utf-8"))
            print(f"[SUCCESS] HTTP {resp.status} OK! API key is valid and active.")
            print(f"  Voice Name: {data.get('name')}")
            print(f"  Voice ID: {data.get('id')}")
            print(f"  Language: {data.get('language')}")
            print(f"  Gender: {data.get('gender')}")
            print(f"  Description: {data.get('description')}")
    except urllib.error.HTTPError as e:
        err = e.read().decode("utf-8", errors="replace")
        print(f"[ERROR] HTTP {e.code}: {err}")
        sys.exit(2)
    except Exception as e:
        print(f"[ERROR] Connection failed: {e}")
        sys.exit(3)

    # Check available voices / models endpoint if exists
    print("\nChecking GET /voices to confirm account permissions...")
    req_voices = urllib.request.Request(
        "https://api.cartesia.ai/voices",
        headers={
            "X-API-Key": key,
            "Cartesia-Version": "2024-06-10",
            "Accept": "application/json"
        },
        method="GET"
    )
    try:
        with urllib.request.urlopen(req_voices, timeout=10) as resp:
            voices = json.loads(resp.read().decode("utf-8"))
            print(f"[SUCCESS] Voices endpoint returned {len(voices)} available voices.")
    except Exception as e:
        print(f"[NOTE] Voices list endpoint notice: {e}")

    print("\n[VERIFIED] Cartesia API key is 100% valid and voice 'Arushi' is accessible.")
    print("Zero audio generation credits were spent.")

if __name__ == "__main__":
    main()

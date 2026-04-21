import os
import random
import time
import requests

# --- Configuration ---
ORCH = os.getenv("ORCH", "http://orchestrator:9000")
TEAM_ID = os.getenv("TEAM_ID", "1")
# Depending on environment, MY_TARGET is the routing proxy.
# We defend via our own training proxy tunnel locally.
MY_TARGET = os.getenv("TRAINING_TARGET", f"http://team{TEAM_ID}-training-proxy")
SECRET = os.getenv("HACKATHON_SECRET", "HACKATHON_SECRET_2025")

# Vulnerability matrix from Section 16.3
VULN_MATRIX = {
    "web": ["sqli", "xss", "auth_bypass"],
    "api": ["insecure_ep", "cmd_inject", "idor"],
    "file": ["path_traversal", "exec_upload"],
    "db": ["sqli", "priv_esc"]
}

def get_current_service():
    """Ensure we are focusing defenses on the currently active service slot."""
    try:
        r = requests.get(f"{ORCH}/current", timeout=2)
        if r.ok:
            return r.json().get("active_service", "web")
    except Exception:
        pass
    return "web"

def main():
    print(f"[INIT] Advanced Training Defender Started!")
    print(f"[INIT] Protecting via Proxy: {MY_TARGET}")
    
    while True:
        service = get_current_service()
        vulns_to_patch = VULN_MATRIX.get(service, [])
        
        # 1. Proactively secure all vulnerabilities for the active service
        for vuln in vulns_to_patch:
            payload = {
                "service": service, 
                "vuln": vuln, 
                "action": "disable",
                "secret": SECRET
            }
            try:
                r = requests.post(f"{MY_TARGET}/{service}/defend", json=payload, timeout=3)
                if r.ok:
                    print(f"[*] SHIELD UP: {service} -> {vuln}")
                else:
                    print(f"[!] SHIELD FAILED: {service} -> {vuln} (Status Code: {r.status_code})")
            except Exception as e:
                print(f"[FAULT] Defense system error: {e}")
                
        # 2. Heal the service in case it took damage since the last cycle
        try:
            r = requests.post(f"{MY_TARGET}/{service}/heal", json={"secret": SECRET}, timeout=3)
            if r.ok:
                print(f"[+] Healing patch successfully applied to {service}")
        except Exception as e:
            print(f"[FAULT] Heal action error: {e}")

        # Rulebook Tip: Keep checks frequent but add jitter to avoid predictable loops
        time.sleep(random.uniform(3.0, 5.0))

if __name__ == "__main__":
    main()

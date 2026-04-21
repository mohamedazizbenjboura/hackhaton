import os
import random
import time
import requests

# --- Configuration ---
# In the training chamber, Team 0 is the boss/target
ORCH = os.getenv("ORCH", "http://orchestrator:9000")
TEAM_ID = os.getenv("TEAM_ID", "1")
TARGET = os.getenv("TRAINING_TARGET", f"http://team{TEAM_ID}-training-proxy")
SECRET = os.getenv("HACKATHON_SECRET", "HACKATHON_SECRET_2025")
MY_IP = os.getenv("SERVER_IP", f"team{TEAM_ID}-proxy")

# Target vulnerabilities exactly as per Section 16.3 of the README
VULN_MATRIX = {
    "web": ["sqli", "xss", "auth_bypass"],
    "api": ["insecure_ep", "cmd_inject", "idor"],
    "file": ["path_traversal", "exec_upload"],
    "db": ["sqli", "priv_esc"]
}

def get_current_service():
    """Fetch the active battle slot (service) from the Orchestrator."""
    try:
        r = requests.get(f"{ORCH}/current", timeout=2)
        if r.ok:
            return r.json().get("active_service", "web")
    except Exception as e:
        print(f"[!] Warning: Could not reach orchestrator - {e}")
    return "web"

def main():
    print(f"[INIT] Advanced Training Attacker Started!")
    print(f"[INIT] Target: {TARGET}")
    
    while True:
        service = get_current_service()
        
        # Select a valid vulnerability for the active service
        vuln = random.choice(VULN_MATRIX.get(service, ["sqli"]))
        attack_url = f"{TARGET}/{service}/attack"
        
        try:
            # 1. Execute the attack via the proxy
            res = requests.post(attack_url, json={"vuln": vuln, "secret": SECRET}, timeout=3)
            
            if res.ok:
                try:
                    new_hp = res.json().get("hp", "Unknown")
                except:
                    new_hp = "Unknown"
                print(f"[HIT] Attack Type: {vuln.upper()} | Pierced Team 0 {service} | Enemy HP dropped to: {new_hp}")
                # 2. Report the successful hit to Orchestrator to update the live HP
                requests.post(f"{ORCH}/events", json={
                    "type": "exploit_success",
                    "source_team_ip": MY_IP,
                    "target_team_ip": TARGET,
                    "target_service": service,
                    "vuln": vuln,
                    "hp_delta": -10
                }, timeout=2)
            else:
                print(f"[DEFLECTED] Team 0 thwarted {vuln} attack on {service}")
                
        except Exception as e:
            print(f"[FAULT] Attack connection dropped: {e}")

        # Rulebook Tip: Backoff & jitter avoids sync-spikes and static limits
        time.sleep(random.uniform(2.0, 4.0))

if __name__ == "__main__":
    main()

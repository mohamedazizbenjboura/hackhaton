import os
import random
import time
import requests

# --- Internal Network Config (Works inside the IDE) ---
ORCH = "http://orchestrator:9000"
TARGET = "http://team1-training-proxy" 
SECRET = os.getenv("HACKATHON_SECRET", "HACKATHON_SECRET_2025")
MY_IP = "team1-proxy"

def get_current_service():
    try:
        r = requests.get(f"{ORCH}/current", timeout=2)
        return r.json().get("active_service", "web")
    except:
        return "web"

def main():
    print("[*] Team 1 Training Bot Started!")
    while True:
        service = get_current_service()
        vuln = random.choice(['sqli', 'xss', 'cmd_inject'])
        attack_url = f"{TARGET}/{service}/attack"
        
        try:
            res = requests.post(attack_url, json={"vulnerability": vuln, "secret": SECRET}, timeout=3)
            if res.ok:
                print(f"[SUCCESS] Hit Team 0 {service} with {vuln}!")
                # IMPORTANT: Report to orchestrator so the HP bar drops
                requests.post(f"{ORCH}/events", json={
                    "type": "exploit_success",
                    "source_team_ip": MY_IP,
                    "target_team_ip": TARGET,
                    "target_service": service,
                    "vuln": vuln,
                    "hp_delta": -10
                }, timeout=2)
            else:
                print(f"[FAILED] Team 0 blocked {vuln} on {service}")
        except Exception as e:
            print(f"[ERROR] {e}")

        time.sleep(4)

if __name__ == "__main__":
    main()

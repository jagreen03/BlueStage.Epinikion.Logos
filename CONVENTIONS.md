# 🚀 BlueStage.Epinikion.Logos — Mission Conventions

_Author: Astronaut-John_  
_Reviewed by: Huston (AI Flight Systems)_  
_Revision: 1.0 — ProtectedFactor Stable Orbit_

---

## 🛰️ Mission Purpose

This conventions log defines **ProtectedFactors**—critical identifiers and URL mappings that must remain stable across all missions, builds, and environments.  
These constants ensure consistent navigation between the **BlueStage** (frontend) and **Epinikion** (backend) systems.

---

## 🧭 Canonical Naming Pattern (ProtectedFactor)

| Layer | Canonical Host / URL Base | Purpose |
|-------|----------------------------|----------|
| **Frontend (Angular)** | `https://BlueStage.local/` | User-facing single-page app |
| **REST API (ASP.NET)** | `https://Epinikion.local/api/` | Backend endpoints consumed by the UI |
| **Local IIS Virtual Directory (optional)** | Same naming alignment | Maintains local test parity |

**Status:** Locked (ProtectedFactor)  
**Change Control:** Modifications require Astronaut-John’s explicit approval and documentation via mission addendum.

---

## 🧩 Environment Evolution

Future environments may extend with controlled suffixes:

| Environment | Example Hostname | Notes |
|--------------|-----------------|-------|
| **QA/Test** | `https://BlueStage.qa/` and `https://Epinikion.qa/api/` | Used for integration and test pipelines |
| **Production** | `https://BlueStage.io/` and `https://Epinikion.io/api/` | Used for end-user deployment |
| **Local** | `*.local` | Developer sandboxes and internal simulation |

The `.local` domain is reserved for on-premise testing. No internal or vendor tool may rename or alias these base hosts.

---

## 🪐 AWWWK Principle (Approximately What We Would Know)

> “When an AI shuffles its linguistic cards, each draw can drift from what we approximately know.”  
> — Primary AWWWK Doctrine

All AI-assisted refactors must align with **AWWWK**:  
- Validate any AI output against these mission constants.  
- Reject “creative” host substitutions (e.g., `/ui`, `/validator`, `/angular`).  
- Preserve brand and intent consistency: _BlueStage is presentation; Epinikion is computation._

---

## 🧰 Engineering Notes

- Angular `environment.ts` and `environment.development.ts` must reference:

  apiBaseUrl: 'https://Epinikion.local/api/'

- C# API launch settings (Properties/launchSettings.json) must listen on:

	https://Epinikion.local:7001
	http://Epinikion.local:7000

CORS policy must allow:
	https://BlueStage.local

---

### ✅ Workaround (Fix for Your View)

If your editor or ChatGPT view breaks nested blocks again, you can use a **single-fence indent** format instead:

- Angular `environment.ts` and `environment.development.ts` must reference:

  apiBaseUrl: 'https://Epinikion.local/api/'

- C# API launch settings (`Properties/launchSettings.json`) must listen on:

	https://Epinikion.local:7001  
	http://Epinikion.local:7000

- CORS policy must allow:

      https://BlueStage.local


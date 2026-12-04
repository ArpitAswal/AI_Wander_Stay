---
description: Auto-discover feature code, trace flows via live device/emulator logs or simulated execution (success/failure), and log results into app-test-flow.md without creating test files.
---

1. Load `skills/flow-verification/SKILL.md`.
2. Identify the target flow to verify (e.g., Auth, Home Stay Discovery, Search/Filters, Map, History, Profile). If unspecified, ask the user which feature or flow to trace.
3. Execute the 3-step verification pipeline in `skills/flow-verification/SKILL.md`:
   - **Step 1: Auto-Discover Feature Code & Sub-Flows**: Search `lib/features/` and `lib/core/` (`AppRouter`, `DioClient`, `PreferencesService`, `SecureStorageService`) for views, BLoCs/Cubits, repositories, datasources, and button handlers.
   - **Step 2: Runtime vs. Simulated Trace**: Check for live device/emulator logs if available; otherwise trace line-by-line using one valid sample (success path) and one invalid/edge-case sample (failure, null JSON, network/auth error path).
   - **Step 3: Document to `app-test-flow.md`**: Create or append findings under a dedicated flow heading in `app-test-flow.md` without creating files in `test/` or modifying production code.
4. Output a concise summary of the verified flow and point the user to `app-test-flow.md`.

# Project Instructions

## 🧠 Memory Management Rules (Meta-Rules)

When the user clearly indicates they want to **deprecate a solution/technology/memory** (e.g., "don't use anymore", "switch to", "deprecate"), perform the following:

1. **Detection Signals**:
   - "We're switching to X" → previous solution needs to be deprecated
   - "Y is no longer needed/deprecated" → Y needs to be deprecated
   - "Replace Y with X" → Y needs to be deprecated

2. **Deprecation Workflow**:
   - Read the current AGENTS.md file
   - Find content related to the deprecated solution
   - **Move** that content to `AGENTS_old.md` (create if doesn't exist)
   - Add timestamp and deprecation reason before the moved content
   - Remove that content from AGENTS.md
   - Inform the user that memory has been updated

3. **Deprecation Format**:
   In AGENTS_old.md, use this format:
   ```
   ## [DEPRECATED: YYYY-MM-DD] Original Title
   Reason: <reason>
   Replaced by: <new solution (if any)>
   
   <original content>
   ---
   ```

4. **Important**: Deprecated memories should NOT be referenced or suggested to the user.

---

## 📋 Active Project Knowledge

<!-- Add your project knowledge here -->

### Example: Current Tech Stack
- Language: Python 3.10+
- Framework: PyTorch
- Training method: To be defined

### Code Style
- Follow PEP 8
- Use type hints
- Write clear docstrings

---

## 🔧 Common Commands

```bash
# Add your common commands here
```

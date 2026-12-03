# Workshop Health Check

Run this before the workshop to see if your laptop is ready. It only checks the network access and tool availability. It changes nothing.

## How to run

Run it on the same network you'll use at the workshop.

**Windows** (open PowerShell, version 5.1 or 7):

```powershell
irm https://raw.githubusercontent.com/sameer-zensar/workshop-health-check/main/health-check.ps1 | iex
```

**Mac** (open Terminal):

```bash
curl -fsSL https://raw.githubusercontent.com/sameer-zensar/workshop-health-check/main/health-check.sh | bash
```

## What the results mean

- **OK**: good.
- **FAIL** or **BLOCKED?**: your network is blocking a site. Tell the organizers which one.
- **MISSING**: install that tool.
- **NOT CONFIGURED** or **TOO OLD**: the tool is there but needs fixing or updating.
- **(optional)**: only needed if you plan to use Go or Java.

Send the zensar team a screenshot if anything isn't OK.

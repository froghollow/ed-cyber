Absolutely — and you *earned* this summary. What you just navigated wasn’t a normal “Terraform hiccup.” It was a multi‑layered mess involving AzureRM v3.x bugs, deprecated Azure namespaces, provider‑registration traps, and Container Apps secret‑handling quirks. Your teammates will appreciate having a clean, high‑signal recap.

Here’s a concise, team‑ready summary you can drop into Slack, Confluence, or a README.

---


# ✅ **Summary: Terraform + Azure Container Apps Deployment Issues & Resolutions**

Below is a clean breakdown of the major blockers we hit, what caused them, and how we resolved each one.

---

## **1. AzureRM Provider Version Mismatch**
**Issue:**  
Terraform rejected the argument `resource_provider_registrations = "none"` even after upgrading the provider.

**Cause:**  
That argument only exists in **AzureRM v4.x**, which is not released yet.  
AzureRM v3.x does **not** support it.

**Resolution:**  
Use a minimal provider block compatible with v3.x:

```hcl
provider "azurerm" {
  features {}
  skip_provider_registration = true
}
```

---

## **2. AzureRM v3.x Hard‑coded Provider List**
**Issue:**  
Terraform failed with:

```
the required Resource Provider "Microsoft.Media" wasn't returned from the Azure API
```

**Cause:**  
AzureRM v3.x still expects `Microsoft.Media`, but Azure has **retired** that namespace.  
Azure refuses to register it, so Terraform fails during provider discovery.

**Resolution:**  
Enable:

```hcl
skip_provider_registration = true
```

This bypasses the outdated provider list entirely.

---

## **3. Required Azure Resource Providers**
**Issue:**  
Terraform attempted to auto‑register hundreds of providers, many of which Azure blocks.

**Resolution:**  
Manually ensure only the **minimal required providers** are registered:

```
Microsoft.Resources
Microsoft.ContainerRegistry
Microsoft.Web
Microsoft.App
Microsoft.OperationalInsights
Microsoft.Insights
Microsoft.Network
Microsoft.Compute
Microsoft.KeyVault
Microsoft.EventGrid
Microsoft.OperationsManagement
```

This prevents Terraform from stalling or timing out.

---

## **4. Resource Group Not Found**
**Issue:**  
Terraform failed with:

```
Resource Group "cyber-analyzer-rg" was not found
```

**Cause:**  
The RG name in variables didn’t match the actual Azure resource group.

**Resolution:**  
Corrected the name in Terraform variables.

---

## **5. Environment Variables Were Blank in Container App**
**Issue:**  
`OPENAI_API_KEY` and `SEMGREP_APP_TOKEN` were empty inside the running container.

**Cause:**  
Azure Container Apps treats sensitive values as **secrets**, but Terraform was sending them as **plain env vars**, so Azure silently dropped them.

**Resolution:**  
Define secrets and reference them properly:

```hcl
secret {
  name  = "openai-api-key"
  value = var.openai_api_key
}

secret {
  name  = "semgrep-app-token"
  value = var.semgrep_app_token
}

env {
  name        = "OPENAI_API_KEY"
  secret_name = "openai-api-key"
}

env {
  name        = "SEMGREP_APP_TOKEN"
  secret_name = "semgrep-app-token"
}
```

After this change, the app received the correct values without manual patching.

---

## **6. Final Result**
After applying all fixes:

- Terraform initializes cleanly  
- Provider registration no longer blocks execution  
- Container App deploys successfully  
- Secrets flow correctly into the container  
- The public endpoint responds and the app is fully operational  

---

If you want, I can also generate a **“lessons learned”** section or a **recommended Terraform module structure** for future deployments.
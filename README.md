# Azure Multi-Hub & Spoke Landing Zone (with Monitoring & DR)

All code strictly follows the `for_each = var.<module>` Child module pattern and `module "<name>" { source = "../../Child/<name>" }` Parent call pattern.

## Folder Structure

```text
multi hub/
├── Child/
│   ├── management_group/        # Tenant Root -> Platform, Landing Zones (Corp, Online), Sandbox
│   ├── rg/                      # Resource Groups
│   ├── vnet/                    # Hub 1, Hub 2 + 4 Spoke VNets
│   ├── subnet/                  # Hub & Spoke subnets (AzureFirewallSubnet, Bastion, Gateway, AppGW, Web, App, DB)
│   ├── public_ip/               # Standard Static PIPs
│   ├── vnet_peering/            # Spoke <-> Hub + Global Hub 1 <-> Hub 2
│   ├── nsg/                     # 3-Tier NSG rules
│   ├── nsg_association/         # Subnet <-> NSG associations
│   ├── route_table/             # UDRs for Spokes & both AzureFirewallSubnets
│   ├── route_table_association/ # Subnet <-> UDR associations
│   ├── firewall_policy/         # Firewall Manager common policy & rule collection groups
│   ├── firewall/                # Hub 1 & Hub 2 Azure Firewalls
│   ├── bastion/                 # Hub 1 & Hub 2 Azure Bastions
│   ├── vpn_gateway/             # Hub 1 & Hub 2 VPN Gateways
│   ├── private_dns_zone/        # privatelink.* DNS Zones
│   ├── private_dns_vnet_link/   # Linked to all 6 VNets
│   ├── key_vault/               # 1 Key Vault per Spoke
│   ├── vm/                      # Web, App, DB VMs across all 4 Spokes
│   ├── waf_policy/              # WAF Policies (OWASP 3.2, Prevention)
│   ├── app_gateway/             # Application Gateways (WAF_v2)
│   ├── front_door/              # Azure Front Door (App1 Active-Passive failover: Prod -> DR)
│   ├── storage_account/         # ASR Staging Cache Storage Account
│   ├── monitoring/              # Log Analytics (CI + SI), Action Group, Diagnostics, Metric & Activity Alerts
│   └── dr/                      # Recovery Services Vaults, VM Backup, Azure Site Recovery (CI -> SI)
└── Parent/
    └── prod/
        ├── provider.tf
        ├── variable.tf
        ├── main.tf
        ├── terraform.tfvars
        └── output.tf
```

## IP Address Plan (Non-overlapping)

| Component | Region | VNet CIDR | Subnets |
| :--- | :--- | :--- | :--- |
| **Hub 1** | Central India | `10.0.0.0/16` | `AzureFirewallSubnet` `10.0.1.0/26`, `AzureBastionSubnet` `10.0.2.0/26`, `GatewaySubnet` `10.0.3.0/27` |
| **App1-Prod** | Central India | `10.1.0.0/16` | `appgw` `.1.0/24`, `web` `.2.0/24`, `app` `.3.0/24`, `db` `.4.0/24` |
| **App1-Dev** | Central India | `10.2.0.0/16` | `appgw` `.1.0/24`, `web` `.2.0/24`, `app` `.3.0/24`, `db` `.4.0/24` |
| **Hub 2** | South India | `10.100.0.0/16` | `AzureFirewallSubnet` `10.100.1.0/26`, `AzureBastionSubnet` `10.100.2.0/26`, `GatewaySubnet` `10.100.3.0/27` |
| **App1-DR** | South India | `10.101.0.0/16` | `appgw` `.1.0/24`, `web` `.2.0/24`, `app` `.3.0/24`, `db` `.4.0/24` |
| **App2-Prod** | South India | `10.102.0.0/16` | `appgw` `.1.0/24`, `web` `.2.0/24`, `app` `.3.0/24`, `db` `.4.0/24` |

## Cross-Region Traffic Flow

`Spoke (CI) → Hub 1 Firewall → Hub 2 Firewall → Spoke (SI)` (and reverse):
- Spoke Web/App/DB subnets: `0.0.0.0/0` & remote region spoke CIDRs → regional Hub Firewall private IP.
- Spoke AppGW subnets: `0.0.0.0/0 → Internet` (required by AppGW v2) & remote region spoke CIDRs → regional Hub Firewall private IP.
- Hub 1 `AzureFirewallSubnet`: `10.101.0.0/16` & `10.102.0.0/16` → Hub 2 Firewall private IP; `0.0.0.0/0 → Internet`.
- Hub 2 `AzureFirewallSubnet`: `10.1.0.0/16` & `10.2.0.0/16` → Hub 1 Firewall private IP; `0.0.0.0/0 → Internet`.

## Before Running `terraform apply`

1. Replace globally unique names in `Parent/prod/terraform.tfvars`:
   - `kv` names (`kv-app1-prod-ci-001`, etc.)
   - `sa` name (`stmasrcacheci001`)
   - `fd_profile`, `fd_endpoint`, `fd_waf` names
   - `action_group` email (`devops-alerts@example.com`)
2. Provide credentials securely via environment variables (PowerShell):
   ```powershell
   $env:ARM_SUBSCRIPTION_ID = "<your-subscription-id>"
   $env:TF_VAR_vm_admin_password = "<your-strong-password>"
   ```
3. Run from `Parent/prod`:
   ```powershell
   terraform init
   terraform validate
   terraform plan
   terraform apply
   ```
4. **Important notes for real Azure deployments**:
   - **Multi-subscription mode**: Uncomment the provider aliases in `Parent/prod/provider.tf` and add `providers = { azurerm = azurerm.<alias> }` on module blocks in `Parent/prod/main.tf`. Also uncomment `mg_subscription_association` in `terraform.tfvars` with real subscription GUIDs.
   - **ASR First-Time Note**: `azurerm_site_recovery_replicated_vm` requires `source_rg_key` and OS disk names to match exact created disk names (`${vm_name}-osdisk`). For initial lab deploys without ASR cost/time, leave `asr_replicated_vm = {}`.
   - **Cost Warning**: Running 2× Azure Firewall, 2× Bastion, 2× VPN Gateway, 4× AppGW WAF_v2, 1× Front Door Premium, and 12 VMs incurs significant Azure charges. Use `terraform destroy` after testing.

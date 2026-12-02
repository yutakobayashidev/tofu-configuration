# Cloudflare Spend Management

Per-product spending caps and alerts for Workers and Durable Objects. Each
policy is account-wide, applies to one product, and either notifies
(`notification`) or blocks usage (`usage_block`) when the threshold is reached
in the current billing period.

The Terraform provider has no `cloudflare_billing_spend_policy` resource yet
([cloudflare/terraform-provider-cloudflare#7473](https://github.com/cloudflare/terraform-provider-cloudflare/issues/7473)),
so these are managed through the dashboard or the `cf` CLI.

## Current policies

| Name                     | product_id        | threshold | action       | policy ID                             |
| ------------------------ | ----------------- | --------- | ------------ | ------------------------------------- |
| Durable Objects hard cap | `durable_objects` | $10       | `usage_block` | `8cc49783-480d-4317-9cc8-19f087e8d39d` |
| Workers hard cap         | `workers`         | $10       | `usage_block` | `a64b439e-e266-40f2-97f1-03b016815207` |

Both use the account's billing notification email (not recorded here). A
`usage_block` policy pauses cost-incurring invocations once the threshold is
reached, but enforcement is asynchronous and is not a guaranteed maximum bill.

## cf CLI

```sh
# Inspect
cf billing spend-policies list
cf billing spend-policies get <POLICY_ID>

# Create a hard cap (usage_block) or an email alert (notification)
cf billing spend-policies create \
  --name 'Durable Objects $10 hard cap' \
  --product-id durable_objects \
  --enabled true \
  --threshold-cents 1000 \
  --action usage_block \
  --notification-email '<email>'

# Update (full replace; fetch the current --if-match <version> first)
cf billing spend-policies update <POLICY_ID> --if-match <VERSION> \
  --name '...' --product-id durable_objects --enabled true \
  --threshold-cents 2000 --action usage_block --notification-email '<email>'

# Delete
cf billing spend-policies delete <POLICY_ID> --if-match <VERSION>
```

Rules: one enabled `usage_block` policy per product (`409` on a second one);
`notification` policies are unlimited. Raising the threshold above the current
balance, disabling, or deleting the policy lifts a block early.

## Migration to OpenTofu

Blocked on `cloudflare_billing_spend_policy` (issue #7473). Once the provider
gains it, declare each policy and import the existing ones with the import ID
`<account_id>/<policy_id>` (the two IDs in the table above), then confirm a
zero-diff plan before applying.

#!/usr/bin/env bash
# Read-only deployed-state checks for the Safe Upload MVP.
#
# This script verifies that key AWS resources still match the repo's intended
# architecture. It intentionally performs no writes and does not require the
# public API key.

set -u

REGION="${AWS_REGION:-eu-west-2}"
BUDGETS_REGION="${AWS_BUDGETS_REGION:-us-east-1}"
BUCKET_NAME="${SAFE_UPLOAD_BUCKET:-safe-upload-platform-mrfingers}"
TABLE_NAME="${SAFE_UPLOAD_TABLE:-safe-upload-files}"
API_NAME="${SAFE_UPLOAD_API_NAME:-safe-upload-api}"
API_STAGE="${SAFE_UPLOAD_API_STAGE:-dev}"
USAGE_PLAN_NAME="${SAFE_UPLOAD_USAGE_PLAN:-safe-upload-basic}"
CREATE_LAMBDA="${SAFE_UPLOAD_CREATE_LAMBDA:-safe-upload-create-file}"
UPDATE_LAMBDA="${SAFE_UPLOAD_UPDATE_LAMBDA:-safe-upload-update-file}"
DASHBOARD_NAME="${SAFE_UPLOAD_DASHBOARD:-safe-upload-platform}"
ALARM_TOPIC_NAME="${SAFE_UPLOAD_ALARM_TOPIC:-safe-upload-alarms}"
BUDGET_NAME="${SAFE_UPLOAD_BUDGET:-safe-upload-monthly}"
DEPLOY_ROLE_NAME="${SAFE_UPLOAD_DEPLOY_ROLE:-safe-upload-github-deploy}"

failures=0
warnings=0

section() {
  printf '\n==> %s\n' "$1"
}

pass() {
  printf 'PASS: %s\n' "$1" >&2
}

warn() {
  warnings=$((warnings + 1))
  printf 'WARN: %s\n' "$1" >&2
}

fail() {
  failures=$((failures + 1))
  printf 'FAIL: %s\n' "$1" >&2
}

normalize() {
  tr '\t' ' ' | xargs
}

aws_text() {
  local output
  if ! output=$(aws "$@" 2>&1); then
    printf '%s' "$output"
    return 1
  fi
  printf '%s' "$output"
}

expect_equals() {
  local label="$1"
  local expected="$2"
  shift 2

  local actual
  if ! actual=$(aws_text "$@"); then
    fail "$label (AWS CLI error: $actual)"
    return
  fi

  actual=$(printf '%s' "$actual" | normalize)
  if [[ "$actual" == "$expected" ]]; then
    pass "$label"
  else
    fail "$label (expected '$expected', got '$actual')"
  fi
}

expect_non_empty() {
  local label="$1"
  shift

  local actual
  if ! actual=$(aws_text "$@"); then
    fail "$label (AWS CLI error: $actual)"
    return 1
  fi

  actual=$(printf '%s' "$actual" | normalize)
  if [[ -n "$actual" && "$actual" != "None" ]]; then
    pass "$label"
    printf '%s' "$actual"
    return 0
  fi

  fail "$label (empty result)"
  return 1
}

command -v aws >/dev/null 2>&1 || {
  echo "ERROR: aws CLI is not installed or not on PATH."
  exit 1
}

section "AWS Identity"
ACCOUNT_ID=""
if ACCOUNT_ID=$(expect_non_empty "AWS credentials resolve an account" sts get-caller-identity --query Account --output text); then
  :
else
  echo "Cannot continue without readable AWS identity."
  exit 1
fi

section "S3"
expect_equals "Bucket public access is fully blocked" "True True True True" \
  s3api get-public-access-block \
  --bucket "$BUCKET_NAME" \
  --query 'PublicAccessBlockConfiguration.[BlockPublicAcls,IgnorePublicAcls,BlockPublicPolicy,RestrictPublicBuckets]' \
  --output text

expect_equals "Bucket versioning is enabled" "Enabled" \
  s3api get-bucket-versioning \
  --bucket "$BUCKET_NAME" \
  --query Status \
  --output text

expect_equals "Bucket default encryption is SSE-S3" "AES256" \
  s3api get-bucket-encryption \
  --bucket "$BUCKET_NAME" \
  --query 'ServerSideEncryptionConfiguration.Rules[0].ApplyServerSideEncryptionByDefault.SSEAlgorithm' \
  --output text

expect_equals "Bucket EventBridge notifications are enabled" "True" \
  s3api get-bucket-notification-configuration \
  --bucket "$BUCKET_NAME" \
  --query "contains(keys(@), 'EventBridgeConfiguration')" \
  --output text

bucket_policy=""
if bucket_policy=$(aws_text s3api get-bucket-policy --bucket "$BUCKET_NAME" --query Policy --output text); then
  if [[ "$bucket_policy" == *"GuardDutyMalwareScanStatus"* && "$bucket_policy" == *"NO_THREATS_FOUND"* ]]; then
    pass "Bucket policy denies unscanned downloads"
  else
    fail "Bucket policy does not reference GuardDuty clean-scan tag"
  fi
else
  fail "Bucket policy is readable (AWS CLI error: $bucket_policy)"
fi

section "DynamoDB"
expect_equals "Files table is active" "ACTIVE" \
  dynamodb describe-table \
  --table-name "$TABLE_NAME" \
  --region "$REGION" \
  --query 'Table.TableStatus' \
  --output text

expect_equals "Files table uses on-demand billing" "PAY_PER_REQUEST" \
  dynamodb describe-table \
  --table-name "$TABLE_NAME" \
  --region "$REGION" \
  --query 'Table.BillingModeSummary.BillingMode' \
  --output text

expect_equals "uploaded_by GSI is active" "ACTIVE" \
  dynamodb describe-table \
  --table-name "$TABLE_NAME" \
  --region "$REGION" \
  --query "Table.GlobalSecondaryIndexes[?IndexName=='uploaded_by-index'].IndexStatus | [0]" \
  --output text

expect_equals "TTL is enabled on expires_at" "ENABLED expires_at" \
  dynamodb describe-time-to-live \
  --table-name "$TABLE_NAME" \
  --region "$REGION" \
  --query '[TimeToLiveDescription.TimeToLiveStatus, TimeToLiveDescription.AttributeName]' \
  --output text

section "Lambda"
for function_name in "$CREATE_LAMBDA" "$UPDATE_LAMBDA"; do
  expect_equals "$function_name is active" "Active" \
    lambda get-function-configuration \
    --function-name "$function_name" \
    --region "$REGION" \
    --query State \
    --output text

  expect_equals "$function_name uses provided.al2023" "provided.al2023" \
    lambda get-function-configuration \
    --function-name "$function_name" \
    --region "$REGION" \
    --query Runtime \
    --output text

  expect_equals "$function_name uses arm64" "arm64" \
    lambda get-function-configuration \
    --function-name "$function_name" \
    --region "$REGION" \
    --query 'Architectures[0]' \
    --output text

  expect_equals "$function_name BUCKET_NAME env matches" "$BUCKET_NAME" \
    lambda get-function-configuration \
    --function-name "$function_name" \
    --region "$REGION" \
    --query 'Environment.Variables.BUCKET_NAME' \
    --output text

  expect_equals "$function_name TABLE_NAME env matches" "$TABLE_NAME" \
    lambda get-function-configuration \
    --function-name "$function_name" \
    --region "$REGION" \
    --query 'Environment.Variables.TABLE_NAME' \
    --output text

  expect_equals "$function_name log retention is 14 days" "14" \
    logs describe-log-groups \
    --log-group-name-prefix "/aws/lambda/$function_name" \
    --region "$REGION" \
    --query "logGroups[?logGroupName=='/aws/lambda/$function_name'].retentionInDays | [0]" \
    --output text
done

section "API Gateway"
REST_API_ID=""
if REST_API_ID=$(expect_non_empty "REST API exists by name" \
  apigateway get-rest-apis \
  --region "$REGION" \
  --query "items[?name=='$API_NAME'].id | [0]" \
  --output text); then
  expect_equals "REST API has $API_STAGE stage" "$API_STAGE" \
    apigateway get-stages \
    --rest-api-id "$REST_API_ID" \
    --region "$REGION" \
    --query "item[?stageName=='$API_STAGE'].stageName | [0]" \
    --output text
fi

USAGE_PLAN_ID=""
if USAGE_PLAN_ID=$(expect_non_empty "Usage plan exists by name" \
  apigateway get-usage-plans \
  --region "$REGION" \
  --query "items[?name=='$USAGE_PLAN_NAME'].id | [0]" \
  --output text); then
  expect_equals "Usage plan throttle and quota match MVP limits" "10.0 20 1000" \
    apigateway get-usage-plan \
    --usage-plan-id "$USAGE_PLAN_ID" \
    --region "$REGION" \
    --query '[throttle.rateLimit, throttle.burstLimit, quota.limit]' \
    --output text
fi

section "GuardDuty And EventBridge"
DETECTOR_ID=""
if DETECTOR_ID=$(expect_non_empty "GuardDuty detector exists" \
  guardduty list-detectors \
  --region "$REGION" \
  --query 'DetectorIds[0]' \
  --output text); then
  expect_equals "GuardDuty detector is enabled" "ENABLED" \
    guardduty get-detector \
    --detector-id "$DETECTOR_ID" \
    --region "$REGION" \
    --query Status \
    --output text
fi

PLAN_ID=""
if PLAN_ID=$(expect_non_empty "GuardDuty malware protection plan exists for bucket" \
  guardduty list-malware-protection-plans \
  --region "$REGION" \
  --query "MalwareProtectionPlans[?ProtectedResource.S3Bucket.BucketName=='$BUCKET_NAME'].MalwareProtectionPlanId | [0]" \
  --output text); then
  expect_equals "GuardDuty malware protection plan is active" "ACTIVE" \
    guardduty get-malware-protection-plan \
    --malware-protection-plan-id "$PLAN_ID" \
    --region "$REGION" \
    --query Status \
    --output text

  expect_equals "GuardDuty malware protection tagging is enabled" "ENABLED" \
    guardduty get-malware-protection-plan \
    --malware-protection-plan-id "$PLAN_ID" \
    --region "$REGION" \
    --query 'Actions.Tagging.Status' \
    --output text
fi

managed_rule=""
if managed_rule=$(aws_text events list-rules \
  --name-prefix DO-NOT-DELETE-AmazonGuardDutyMalwareProtectionS3 \
  --region "$REGION" \
  --query 'Rules[0].Name' \
  --output text); then
  if [[ "$(printf '%s' "$managed_rule" | normalize)" != "None" && -n "$(printf '%s' "$managed_rule" | normalize)" ]]; then
    pass "GuardDuty managed EventBridge rule exists"
  else
    fail "GuardDuty managed EventBridge rule exists"
  fi
else
  fail "GuardDuty managed EventBridge rule exists (AWS CLI error: $managed_rule)"
fi

result_rule_found=""
rules=""
if rules=$(aws_text events list-rules --region "$REGION" --query 'Rules[].Name' --output text); then
  while IFS= read -r rule_name; do
    [[ -z "$rule_name" ]] && continue
    pattern=$(aws_text events describe-rule --name "$rule_name" --region "$REGION" --query EventPattern --output text 2>/dev/null || true)
    [[ "$pattern" == "None" || -z "$pattern" ]] && continue
    if [[ "$pattern" == *"GuardDuty Malware Protection Object Scan Result"* && "$pattern" == *"$BUCKET_NAME"* ]]; then
      targets=$(aws_text events list-targets-by-rule --rule "$rule_name" --region "$REGION" --query 'Targets[].Arn' --output text)
      if [[ "$targets" == *":function:$UPDATE_LAMBDA"* ]]; then
        result_rule_found="$rule_name"
        break
      fi
    fi
  done < <(printf '%s' "$rules" | tr '\t' '\n')
else
  fail "EventBridge rules are listable (AWS CLI error: $rules)"
fi

if [[ -n "$result_rule_found" ]]; then
  pass "GuardDuty scan-result rule targets $UPDATE_LAMBDA ($result_rule_found)"
else
  fail "GuardDuty scan-result EventBridge rule targets $UPDATE_LAMBDA"
fi

section "CloudWatch And SNS"
expect_equals "CloudWatch dashboard exists" "$DASHBOARD_NAME" \
  cloudwatch get-dashboard \
  --dashboard-name "$DASHBOARD_NAME" \
  --region "$REGION" \
  --query DashboardName \
  --output text

for alarm_name in safe-upload-create-file-errors safe-upload-update-file-errors safe-upload-api-5xx; do
  expect_equals "Alarm exists: $alarm_name" "$alarm_name" \
    cloudwatch describe-alarms \
    --alarm-names "$alarm_name" \
    --region "$REGION" \
    --query 'MetricAlarms[0].AlarmName' \
    --output text
done

expect_non_empty "Alarm SNS topic exists" \
  sns list-topics \
  --region "$REGION" \
  --query "Topics[?contains(TopicArn, ':$ALARM_TOPIC_NAME')].TopicArn | [0]" \
  --output text >/dev/null

section "Budget"
expect_equals "Monthly budget exists" "$BUDGET_NAME" \
  budgets describe-budget \
  --account-id "$ACCOUNT_ID" \
  --budget-name "$BUDGET_NAME" \
  --region "$BUDGETS_REGION" \
  --query 'Budget.BudgetName' \
  --output text

expect_equals "Monthly budget has three notifications" "3" \
  budgets describe-notifications-for-budget \
  --account-id "$ACCOUNT_ID" \
  --budget-name "$BUDGET_NAME" \
  --region "$BUDGETS_REGION" \
  --query 'length(Notifications)' \
  --output text

section "GitHub Deploy Role"
expect_equals "OIDC deploy role exists" "$DEPLOY_ROLE_NAME" \
  iam get-role \
  --role-name "$DEPLOY_ROLE_NAME" \
  --query 'Role.RoleName' \
  --output text

trust_policy=""
if trust_policy=$(aws_text iam get-role --role-name "$DEPLOY_ROLE_NAME" --query 'Role.AssumeRolePolicyDocument' --output json); then
  if [[ "$trust_policy" == *"token.actions.githubusercontent.com"* && "$trust_policy" == *"repo:wheresdiasd/safe-upload-platform:ref:refs/heads/main"* ]]; then
    pass "OIDC deploy role trust is scoped to GitHub main"
  else
    fail "OIDC deploy role trust is not scoped to GitHub main"
  fi
else
  fail "OIDC deploy role trust is readable (AWS CLI error: $trust_policy)"
fi

section "Summary"
if (( failures == 0 )); then
  if (( warnings > 0 )); then
    printf 'AWS verification PASSED with %d warning(s).\n' "$warnings"
  else
    printf 'AWS verification PASSED.\n'
  fi
  exit 0
fi

printf 'AWS verification FAILED with %d failure(s) and %d warning(s).\n' "$failures" "$warnings"
exit 1

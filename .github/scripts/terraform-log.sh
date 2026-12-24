#!/usr/bin/env bash
# Prints a Terraform plan or apply output (file $2, kind $1: plan | apply) to
# the log and the job summary of .github/workflows/terraform.yml.
#
# Private repository: the whole output, but the outputs block (it holds the
# demo configuration). Public repository (PRIVATE_REPOSITORY != "true"):
# only the resources that change and the result lines, never their values;
# errors are printed (Terraform's error box, "│" lines).
set -euo pipefail

kind=$1
file=$2

# The outputs block ("Outputs:" / "Changes to Outputs:") is never printed
without_outputs() {
  sed -E '/^(Changes to )?Outputs:/,$d' "$file"
}

if [ "${PRIVATE_REPOSITORY:-}" = "true" ]; then
  details=$(without_outputs)
elif [ "$kind" = "plan" ]; then
  details=$(without_outputs | grep -E '^  # |^(Plan:|No changes)|^│|^Error' || true)
else
  details=$(without_outputs | grep -E ': (Creating|Modifying|Destroying|Creation complete|Modifications complete|Destruction complete)|^Apply complete|^│|^Error' | sed -E 's/\[id=[^]]*\]//' || true)
fi

echo "$details"
{
  echo "### Terraform $kind: ${CUSTOMER:-}"
  echo '```'
  echo "$details"
  echo '```'
  if [ "${PRIVATE_REPOSITORY:-}" != "true" ]; then
    echo "Public repository: values hidden, run the plan locally for the details (terraform/README.md)."
  fi
} >> "$GITHUB_STEP_SUMMARY"

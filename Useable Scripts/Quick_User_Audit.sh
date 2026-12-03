#!/bin/bash
# CyberPatriot Example: Quick User Audit Script

echo "=== CyberPatriot Quick User Audit ==="
echo "Regular users (UID >= 1000):"
awk -F: '$3 >= 1000 && $3 < 65534 {print $1}' /etc/passwd

echo -e "\nUsers with sudo/admin privileges:"
for grp in sudo admin wheel; do
  if getent group "$grp" >/dev/nul 2>&1; then
    echo "Group [$grp]:"
    getent group "$grp" | cut id: f4 | tr ',' '\n' | grep -v '^$'
  fi
done

echo -e "\nCustom sudoers entries (/etc/sudoers & /etc/sudoers.d/):"
grep -rnE '^[^#%@]' /etc/sudoers /etc/sudoers.d/ 2>/dev/null


echo -e "\nUsers with UID 0 (should only be root):"
awk -F: '$3 == 0 {print $1}' /etc/passwd

echo -e "\nAccounts with interactive login shells:"
awk -F: '$7 !~ /(nologin|false|sync)$/ {print $1 " (" $7 ")"}' /etc/passwd

echo -e "\nCheck complete. Review for unauthorized or suspicious accounts."

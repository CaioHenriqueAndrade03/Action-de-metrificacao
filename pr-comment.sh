#!/bin/bash

echo "Generating PR comment..."

cat > pr-comment.md << EOF
## Code Quality Report

### Result: **$GRADE** ($CURRENT_NUM/5)

**Status:** $([[ $CURRENT_NUM -ge $MINIMUM_NUM ]] && echo "✅ PASSED" || echo "❌ FAILED (minimum: $MINIMUM_GRADE)")

**Configuration:**
- Minimum Grade: $MINIMUM_GRADE
- Fail on Bad Grade: $FAIL_ON_MINIMUM_GRADE

### Summary
- **Issues Found:** $TOTAL_ISSUES
- **Debt Ratio:** $DEBT_RATIO%
- **Lines Analyzed:** $TOTAL_LINES

### By Severity
High: $HIGH_ISSUES | Medium: $MEDIUM_ISSUES | Low: $LOW_ISSUES | Info: $INFO_ISSUES

### By Category  
Duplication: $DUPLICATION_COUNT | Structure: $STRUCTURE_COUNT | Maintainability: $MAINTAINABILITY_COUNT | Security: $SECURITY_COUNT | Reliability: $RELIABILITY_COUNT | Bugs: $BUGS_COUNT

$([[ $CURRENT_NUM -lt $MINIMUM_NUM ]] && echo "
### 🚨 Action Required
- Current grade ($GRADE) is below minimum required ($MINIMUM_GRADE)
- Focus on fixing **$HIGH_ISSUES high priority** issues first
- Build will $([[ $FAIL_ON_MINIMUM_GRADE = "true" ]] && echo "**FAIL**" || echo "**continue with warning**")
" || echo "")
EOF

echo "SUCCESS: PR comment generated: pr-comment.md"
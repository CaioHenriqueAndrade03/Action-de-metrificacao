#!/bin/bash

echo "Setting up GitHub Actions integration..."
MINIMUM_GRADE="${MINIMUM_GRADE:-B}"
FAIL_ON_MINIMUM_GRADE="${FAIL_ON_MINIMUM_GRADE:-true}"
TOTAL_LINES=${TOTAL_LINES:-1}

get_debt_status() {
    local ratio=$1

    if (( $(echo "$ratio <= 5.0" | bc -l) )); then
        echo "🟢 Excellent"
    elif (( $(echo "$ratio <= 10.0" | bc -l) )); then
        echo "🔵 Good"
    elif (( $(echo "$ratio <= 20.0" | bc -l) )); then
        echo "🟡 Acceptable"
    else
        echo "🔴 Poor"
    fi
}
if [[ -n "$GITHUB_STEP_SUMMARY" ]]; then

  QUALITY_GATE_PASSED=$([[ "$CURRENT_NUM" -ge "$MINIMUM_NUM" ]] && echo "true" || echo "false")
  case "$GRADE" in
    "A") GRADE_ICON="🟢" ;;
    "B") GRADE_ICON="🔵" ;;
    "C") GRADE_ICON="🟡" ;;
    "D") GRADE_ICON="🟠" ;;
    "E") GRADE_ICON="🔴" ;;
    *) GRADE_ICON="❓" ;;
  esac

  if [[ "$QUALITY_GATE_PASSED" == "true" ]]; then
    GATE_STATUS="**PASSED**"
    GATE_ICON="✅"
  else
    GATE_STATUS="**FAILED**"
    GATE_ICON="❌"
  fi

  {
    echo "# 📊 Code Quality Analysis Report"
    echo
    echo "## $GATE_ICON Quality Gate Status"
    echo
    echo "| Metric | Value | Status |"
    echo "|--------|-------|--------|"
    echo "| **Overall Grade** | $GRADE_ICON **$GRADE** | $([[ "$GRADE" == "A" || "$GRADE" == "B" ]] && echo "✅ Good" || echo "⚠️ Needs Improvement") |"
    echo "| **Minimum Required** | **$MINIMUM_GRADE** | Required threshold |"
    echo "| **Quality Gate** | $GATE_STATUS | $([[ "$FAIL_ON_MINIMUM_GRADE" == "true" ]] && echo "Enforcement: ON" || echo "Enforcement: OFF") |"
    echo
    echo "## 📈 Detailed Ratings"
    echo
    echo "| Category | Rating | Details |"
    echo "|----------|--------|---------|"
    echo "|  **Maintainability** | **$maintainability_rating** | Technical Debt Ratio: ${DEBT_RATIO}% |"
    echo "|  **Reliability** | **$reliability_rating** | Bugs Found: $BUGS_COUNT |"
    echo "|  **Security** | **$security_rating** | Vulnerabilities: $SECURITY_COUNT |"
    echo "|  **Duplication** | **$duplication_rating** | Duplicated Lines: $DUPLICATION_COUNT ($DUPLICATION_DENSITY %) |"
    echo
    echo "## Project Metrics"
    echo
    echo "| Metric | Value | Impact |"
    echo "|--------|-------|--------|"
    echo "| **Lines of Code** | $TOTAL_LINES | Project size |"
    echo "| **Technical Debt** | $total_effort min ($(echo "scale=1; $total_effort/60" | bc)h) | Time to fix issues |"
    echo "| **Debt Ratio** | ${DEBT_RATIO}% | $(get_debt_status "$DEBT_RATIO") |"
    echo "| **Duplication** | ${DUPLICATION_DENSITY}% | Code reuse efficiency |"
    echo
    echo "##  Issues Breakdown"
    echo
    echo "| Severity | Count | Density (per 1K LOC) |"
    echo "|----------|-------|---------------------|"
    echo "| 🔴 **High (Bugs)** | $HIGH_ISSUES | $(echo "scale=1; ($HIGH_ISSUES / $TOTAL_LINES) * 1000" | bc) |"
    echo "| 🟡 **Low (Smells)** | $LOW_ISSUES | $(echo "scale=1; ($LOW_ISSUES / $TOTAL_LINES) * 1000" | bc) |"
    echo "| 🔐 **Security** | $SECURITY_COUNT | Critical vulnerabilities |"
    echo "| **Total Issues** | $TOTAL_ISSUES | $(echo "scale=1; ($TOTAL_ISSUES / $TOTAL_LINES) * 1000" | bc) |"
    echo
    echo "## 💡 Recommendations"
    echo
    case "$GRADE" in
      "A")
        echo "**Excellent code quality!** Your code meets the highest standards. Keep up the great work!"
        ;;
      "B")
        echo "**Good code quality!** Minor improvements could elevate your code to excellent standards."
        ;;
      "C")
        echo " **Acceptable code quality.** Consider addressing technical debt and code smells to improve maintainability."
        ;;
      "D")
        echo "**Poor code quality detected.** Immediate attention needed:"
        echo "- Address high-priority bugs and security vulnerabilities"
        echo "- Reduce technical debt ratio"
        echo "- Improve code structure and reduce duplication"
        ;;
      "E")
        echo "**Critical code quality issues!** Urgent action required:"
        echo "- **Priority 1:** Fix all bugs and security vulnerabilities"
        echo "- **Priority 2:** Refactor duplicated code"
        echo "- **Priority 3:** Address technical debt systematically"
        ;;
    esac
    echo
    echo "---"
    echo "*Analysis completed on $(date)*"
  } >> "$GITHUB_STEP_SUMMARY"

  echo "GitHub Step Summary generated"
else
  echo "GITHUB_STEP_SUMMARY not set. Skipping GitHub summary output."
fi
#!/bin/bash

MINIMUM_GRADE="${MINIMUM_GRADE:-C}"
FAIL_ON_MINIMUM_GRADE="${FAIL_ON_MINIMUM_GRADE:-false}"
ACTION_PATH="${ACTION_PATH}"

SMELLS_FILE=smells_report.json
METRICS_FILE=metrics_report.json

echo "=== QUALITY METRICS CALCULATOR ==="
echo

calculate_maintainability_rating() {
    local ratio=$1
    if (( $(echo "$ratio <= 5" | bc -l) )); then
        echo "A"
    elif (( $(echo "$ratio <= 10" | bc -l) )); then
        echo "B"
    elif (( $(echo "$ratio <= 20" | bc -l) )); then
        echo "C"
    elif (( $(echo "$ratio <= 50" | bc -l) )); then
        echo "D"
    else
        echo "E"
    fi
}

calculate_duplication_rating() {
    local ratio=$1
    if (( $(echo "$ratio <= 10" | bc -l) )); then
        echo "A"
    elif (( $(echo "$ratio <= 15" | bc -l) )); then
        echo "B"
    elif (( $(echo "$ratio <= 25" | bc -l) )); then
        echo "C"
    elif (( $(echo "$ratio <= 40" | bc -l) )); then
        echo "D"
    else
        echo "E"
    fi
}

smells_content=$(cat "$SMELLS_FILE")
if [[ "$smells_content" == "[]" || -z "$smells_content" || "$smells_content" == "{}" ]]; then
    echo "EMPTY SMELLS REPORT - Using default values"
    echo "=============================================="
    total_effort=0
    duplicated_lines=0
    total_issues=0
    bugs=0
    vulnerabilities=0
    code_smells=0
    
    echo "No issues found in the project!"
    echo
else
    echo "ANALYZING FOUND ISSUES"
    echo "========================="
    total_effort=$(jq '[.[] | .effortMinutes] | add // 0' "$SMELLS_FILE")
    duplicated_lines=$(jq '[.[] | select(.category == "CATEGORY_DUPLICATION") | .value] | add // 0' "$SMELLS_FILE")
    total_issues=$(jq '. | length' "$SMELLS_FILE")
    bugs=$(jq '[.[] | select(.level == "LEVEL_HIGH")] | length' "$SMELLS_FILE")
    vulnerabilities=$(jq '[.[] | select(.category == "CATEGORY_SECURITY")] | length' "$SMELLS_FILE")
    code_smells=$(jq '[.[] | select(.category == "CATEGORY_DUPLICATION" or .category == "CATEGORY_STRUCTURE")] | length' "$SMELLS_FILE")
fi

echo "PROJECT LINES OF CODE"
echo "========================"
project_lines=$(jq '.stats[] | select(.path == "app") | .lines' "$METRICS_FILE")
project_code_lines=$(jq '.stats[] | select(.path == "app") | .codeLines' "$METRICS_FILE")

if [ -z "$project_lines"] ||
["$project_lines" == "null" ]; 
then
    project_lines=$(jq '.stats[] | select(.path == "api") 
    | .lines' "$METRICS_FILE")
    project_code_lines=$(jq '.stats[] | select(.path == "api") 
    | .codeLines' "$METRICS_FILE")

elif [ -z "$project_lines"] ||
["$project_lines" == "null" ]; 
then
    project_lines=$(jq '.stats[] | select(.path == "src") 
    | .lines' "$METRICS_FILE")
    project_code_lines=$(jq '.stats[] | select(.path == "src") 
    | .codeLines' "$METRICS_FILE")
fi
total_lines=${project_lines:-$project_code_lines}

project_lines=${project_lines:-0}
project_code_lines=${project_code_lines:-0}
total_lines=${total_lines:-0}

if [[ $project_code_lines -eq 0 ]]; then
    project_code_lines=$(jq '[.stats[] | .codeLines] | add // 0' "$METRICS_FILE")
    total_lines=$(jq '[.stats[] | .lines] | add // 0' "$METRICS_FILE")
fi

if [[ $project_code_lines -eq 0 ]]; then
    project_code_lines=1
fi
if [[ $total_lines -eq 0 ]]; then
    total_lines=$project_code_lines
fi


echo "Lines of Code (LOC): $project_code_lines"
echo "Total lines: $total_lines"

echo
echo "TECHNICAL DEBT"
echo "================="
total_effort=$(jq '[.[] | .effortMinutes] | add' "$SMELLS_FILE")
echo "Total Technical Debt: $total_effort minutes ($(echo "scale=2; $total_effort/60" | bc) hours)"

echo
echo "TECHNICAL DEBT RATIO"
echo "======================="

cost_per_line=20
development_cost=$(echo "$project_code_lines * $cost_per_line" | bc)
td_ratio=$(echo "scale=2; ($total_effort / $development_cost) * 100" | bc)

if [[ $total_effort -eq 0 ]]; then
    td_ratio=0.00
    echo "No Technical Debt detected"
    maintainability_rating="A"
else
    td_ratio=$(echo "scale=2; ($total_effort / $development_cost) * 100" | bc)
    maintainability_rating=$(calculate_maintainability_rating "$td_ratio")
fi

echo "Lines of Code: $project_code_lines"
echo "Development cost: $development_cost minutes ($cost_per_line min/line)"
echo "Technical Debt Ratio: $td_ratio%"
echo "Maintainability Rating: $maintainability_rating"

echo
echo "DUPLICATION"
echo "=============="
duplicated_lines=${duplicated_lines:-0}
if [[ -z "$duplicated_lines" || "$duplicated_lines" == "null" ]]; then
    duplicated_lines=0
fi

if [[ -z "$project_code_lines" || "$project_code_lines" == "null" || "$project_code_lines" -eq 0 ]]; then
    project_code_lines=1
fi

if [[ $duplicated_lines -eq 0 ]]; then
    duplication_density=0.00
    echo "No duplication detected"
    duplication_rating="A"
else
    if [[ $project_code_lines -gt 0 ]]; then
        duplication_density=$(echo "scale=2; ($duplicated_lines / $project_code_lines) * 100" | bc)
    else
        duplication_density=0.00
    fi
    duplication_rating=$(calculate_duplication_rating "$duplication_density")
fi

echo "Duplicated lines: $duplicated_lines"
echo "Code lines (used for calculation): $project_code_lines"
echo "Duplication density: $duplication_density%"
echo "Duplication Rating: $duplication_rating"

echo
echo "ISSUES"
echo "========="

echo "Total issues: $total_issues"
echo "Bugs: $bugs"
echo "Vulnerabilities: $vulnerabilities" 
echo "Code Smells: $code_smells"

if [[ $total_issues -eq 0 || $project_code_lines -eq 0 ]]; then
    issues_density=0.0
else
    issues_density=$(echo "scale=1; ($total_issues / $project_code_lines) * 1000" | bc)
fi

echo "Issues density: $issues_density per 1000 lines of code"

echo
echo "FINAL RATINGS"
echo "==============="

reliability_rating="A"
if [[ $bugs -gt 0 ]]; then
    reliability_rating="E"
fi

security_rating="A"
if [[ $vulnerabilities -gt 0 ]]; then
    security_rating="E"
fi

echo "Maintainability Rating: $maintainability_rating (TD Ratio: $td_ratio%)"
echo "Reliability Rating: $reliability_rating (Bugs: $bugs)"
echo "Security Rating: $security_rating (Vulnerabilities: $vulnerabilities)"
echo "Duplication Rating: $duplication_rating (Duplication: $duplication_density%)"

echo
echo "QUALITY GATE"
echo "==============="

worst_rating="A"
ratings=("$maintainability_rating" "$reliability_rating" "$security_rating" "$duplication_rating")

for rating in "${ratings[@]}"; do
    case $rating in
        "E") worst_rating="E"; break ;;
        "D") [[ "$worst_rating" != "E" ]] && worst_rating="D" ;;
        "C") [[ "$worst_rating" != "E" && "$worst_rating" != "D" ]] && worst_rating="C" ;;
        "B") [[ "$worst_rating" == "A" ]] && worst_rating="B" ;;
    esac
done

echo "Worst Rating: $worst_rating"
if [[ $CURRENT_NUM -lt $MINIMUM_NUM ]]; then
    echo "QUALITY GATE FAILED: Grade $GRADE is below minimum required grade $MINIMUM_GRADE"
    echo "Process will exit with error code 1"
    exit 1
else
    echo "QUALITY GATE PASSED: Grade $GRADE meets minimum required grade $MINIMUM_GRADE"
fi

export GRADE="$worst_rating"
export CURRENT_NUM=$(case "$GRADE" in A) echo 5;; B) echo 4;; C) echo 3;; D) echo 2;; E) echo 1;; esac)
export MINIMUM_NUM=$(case "$MINIMUM_GRADE" in A) echo 5;; B) echo 4;; C) echo 3;; D) echo 2;; E) echo 1;; esac)
export FAIL_ON_MINIMUM_GRADE
export DEBT_RATIO=$td_ratio
export DUPLICATION_DENSITY=$duplication_density
export DUPLICATION_COUNT=$duplicated_lines
export TOTAL_LINES=$project_code_lines
export total_effort
export HIGH_ISSUES=$bugs
export LOW_ISSUES=$code_smells
export SECURITY_COUNT=$vulnerabilities
export TOTAL_ISSUES=$total_issues
export BUGS_COUNT=$bugs
export maintainability_rating
export reliability_rating
export security_rating
export duplication_rating
export ACTION_PATH

echo "QUALITY GATE VALIDATION"
echo "=========================="
echo "Current Grade: $GRADE (numeric: $CURRENT_NUM)"
echo "Minimum Required Grade: $MINIMUM_GRADE (numeric: $MINIMUM_NUM)"
echo "Fail on Minimum Grade: $FAIL_ON_MINIMUM_GRADE"

if [ -n "$GITHUB_ACTIONS" ]; then
  echo ""
  echo "Integrating with GitHub Actions..."
  echo "ACTION_PATH value: '$ACTION_PATH'"
  echo "Looking for script at: ${ACTION_PATH}/github-actions-integration.sh"
  
    if [ -f "${ACTION_PATH}/github-actions-integration.sh" ]; then
        echo "Script found, checking permissions..."
        ls -la "${ACTION_PATH}/github-actions-integration.sh"
        
        echo "Executing GitHub Actions integration script..."
        bash "${ACTION_PATH}/github-actions-integration.sh"
        
        integration_exit_code=$?
        echo "Integration script exit code: $integration_exit_code"
        
        if [ $integration_exit_code -ne 0 ]; then
        echo "GitHub Actions integration script failed with exit code $integration_exit_code"
        else
        echo "GitHub Actions integration completed successfully"
        fi
    else
        echo "github-actions-integration.sh not found at expected location"
        exit 1
    fi
fi

if [[ "$FAIL_ON_MINIMUM_GRADE" == "true" ]]; then
    if [[ $CURRENT_NUM -lt $MINIMUM_NUM ]]; then
        echo "QUALITY GATE FAILED: Grade $GRADE is below minimum required grade $MINIMUM_GRADE"
        echo "Process will exit with error code 1"
        exit 1
    else
        echo "QUALITY GATE PASSED: Grade $GRADE meets minimum required grade $MINIMUM_GRADE"
    fi
else
    echo "QUALITY GATE INFO: Fail on minimum grade is disabled, continuing regardless of grade"
    echo "Current Grade: $GRADE Minimum Grade: $MINIMUM_GRADE"
fi

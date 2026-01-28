#!/usr/bin/env bash

set -euo pipefail

# XDG state directory for storing last test info
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/run-test"
mkdir -p "$STATE_DIR"

# Get a safe filename from current directory path
get_state_file() {
    local dir_hash
    dir_hash=$(echo "$PWD" | md5sum | cut -d' ' -f1)
    echo "$STATE_DIR/$dir_hash"
}

save_last_test() {
    local mode="$1"
    local arg="$2"
    local state_file
    state_file=$(get_state_file)
    echo "$mode" > "$state_file"
    echo "$arg" >> "$state_file"
}

load_last_test() {
    local state_file
    state_file=$(get_state_file)
    if [[ -f "$state_file" ]]; then
        cat "$state_file"
    else
        echo ""
    fi
}

usage() {
    cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Run tests based on project context.

Options:
    --all           Run all tests
    --file FILE     Run tests from specific file
    --test IDENT    Run specific test (e.g., filename:line)
    --last          Re-run the last test for this directory
    -h, --help      Show this help message

Context detection:
    - Altworx integration tests: ~/workspace/altworx/* with 'integration' in path
    - Elixir projects: mix.exs present
    - Vitest projects: package.json + node_modules/vitest
    - Jest projects: package.json + node_modules/jest
EOF
    exit 0
}

run_altworx_integration() {
    local mode="$1"
    local arg="$2"
    local app_name
    local test_path="$arg"

    # Extract app name from path: apps/{APP_NAME}/...
    if [[ "$test_path" =~ apps/([^/]+)/ ]]; then
        app_name="${BASH_REMATCH[1]}"
    else
        echo "Error: Could not extract app name from path: $test_path" >&2
        exit 1
    fi

    echo "Running Altworx integration test for app: $app_name"

    case "$mode" in
        all)
            echo make "integration-test-$app_name"
            make "integration-test-$app_name"
            ;;
        file|test)
            echo make "integration-test-$app_name" MIX_TEST="$test_path"
            make "integration-test-$app_name" MIX_TEST="$test_path"
            ;;
    esac
}

run_mix_test() {
    local mode="$1"
    local arg="$2"

    echo "Running mix test..."

    case "$mode" in
        all)
            echo mix test
            mix test
            ;;
        file|test)
            echo mix test "$arg"
            mix test "$arg"
            ;;
    esac
}

run_vitest() {
    local mode="$1"
    local arg="$2"

    echo "Running vitest..."

    case "$mode" in
        all)
            echo npm test run
            npm test run
            ;;
        file|test)
            echo npm test run "$arg"
            npm test run "$arg"
            ;;
    esac
}

run_jest() {
    local mode="$1"
    local arg="$2"

    echo "Running jest..."

    case "$mode" in
        all)
            echo npm test
            npm test
            ;;
        file|test)
            echo npm test "$arg"
            npm test "$arg"
            ;;
    esac
}

is_altworx_integration() {
    local arg="$1"

    # Check if we're in ~/workspace/altworx/* AND the arg contains 'integration' or 'apps/solutions'
    if [[ "$PWD" == "$HOME/workspace/altworx"* ]] && [[ "$arg" == *"integration"* || "$arg" == *"apps/solutions"* ]]; then
        return 0
    fi
    return 1
}

detect_and_run() {
    local mode="$1"
    local arg="${2:-}"

    # Save for --last functionality
    save_last_test "$mode" "$arg"

    # 1. Check for Altworx integration tests
    if [[ -n "$arg" ]] && is_altworx_integration "$arg"; then
        run_altworx_integration "$mode" "$arg"
        return $?
    fi

    # 2. Check for Elixir project (mix.exs)
    if [[ -f "mix.exs" ]]; then
        run_mix_test "$mode" "$arg"
        return $?
    fi

    # 3. Check for Node.js project (package.json)
    if [[ -f "package.json" ]]; then
        # 3.1 Check for vitest
        if [[ -d "node_modules/vitest" ]]; then
            run_vitest "$mode" "$arg"
            return $?
        fi

        # 3.2 Check for jest
        if [[ -d "node_modules/jest" ]]; then
            run_jest "$mode" "$arg"
            return $?
        fi

        echo "Error: package.json found but neither vitest nor jest detected in node_modules/" >&2
        exit 1
    fi

    # 4. No matching project type found
    echo "Error: Could not detect project type." >&2
    echo "Supported projects:" >&2
    echo "  - Elixir (mix.exs)" >&2
    echo "  - Node.js with Vitest (package.json + node_modules/vitest)" >&2
    echo "  - Node.js with Jest (package.json + node_modules/jest)" >&2
    echo "  - Altworx integration tests (~/workspace/altworx/* with 'integration' in path)" >&2
    exit 1
}

main() {
    local mode=""
    local arg=""

    if [[ $# -eq 0 ]]; then
        usage
    fi

    while [[ $# -gt 0 ]]; do
        case "$1" in
            -h|--help)
                usage
                ;;
            --all)
                mode="all"
                shift
                ;;
            --file)
                mode="file"
                if [[ -z "${2:-}" ]]; then
                    echo "Error: --file requires a filename argument" >&2
                    exit 1
                fi
                arg="$2"
                shift 2
                ;;
            --test)
                mode="test"
                if [[ -z "${2:-}" ]]; then
                    echo "Error: --test requires an identifier argument" >&2
                    exit 1
                fi
                arg="$2"
                shift 2
                ;;
            --last)
                local last_data
                last_data=$(load_last_test)
                if [[ -z "$last_data" ]]; then
                    echo "Error: No previous test run found for this directory" >&2
                    exit 1
                fi
                mode=$(echo "$last_data" | head -n1)
                arg=$(echo "$last_data" | tail -n1)
                echo "Re-running last test: mode=$mode, arg=$arg"
                shift
                ;;
            *)
                echo "Error: Unknown option: $1" >&2
                usage
                ;;
        esac
    done

    if [[ -z "$mode" ]]; then
        echo "Error: No action specified. Use --all, --file, --test, or --last" >&2
        exit 1
    fi

    local exit_code=0
    detect_and_run "$mode" "$arg" || exit_code=$?

    if [[ $exit_code -eq 0 ]]; then
        echo "Finished successfully"
    else
        echo "Finished with errors"
    fi

    exit $exit_code
}

main "$@"

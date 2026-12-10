
#!/usr/bin/env bash

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
PREMAKE="$SCRIPT_DIR/premake5"
EXIT_CODE=0
INTERRUPTED=0
RESULT="Project files generated successfully."

trap 'INTERRUPTED=1' INT

finish() {
    printf '\n%s\n' "$RESULT"
    read -r -p "Press Enter to exit... " _ || true
}

cancel() {
    RESULT="Project generation canceled."
    if (( INTERRUPTED )); then
        EXIT_CODE=130
    fi
}

if [[ ! -x "$PREMAKE" ]]; then
    RESULT="Premake executable not found or not executable: $PREMAKE"
    EXIT_CODE=1
    finish
    exit "$EXIT_CODE"
fi

if ! cd -- "$ROOT_DIR"; then
    RESULT="Could not open project directory: $ROOT_DIR"
    EXIT_CODE=1
    finish
    exit "$EXIT_CODE"
fi

ACTION=""
BUILD_GAME=0

if (( $# > 0 )); then
    ACTION="${1:-gmake}"
    if [[ "${2:-}" == "--build-game" ]]; then
        BUILD_GAME=1
    fi
else
    while :; do
        printf '\nPress Ctrl+C at a prompt to cancel.\n'
        printf '%s\n' \
            "Select a Linux project generator:" \
            "  1. GNU Make" \
            "  2. GNU Make (legacy)" \
            "  3. Ninja" \
            "  4. CodeLite" \
            "  0. Exit"
        if ! read -r -p "Select a generator: " selection; then
            cancel
            finish
            exit "$EXIT_CODE"
        fi

        case "$selection" in
            1) ACTION="gmake"; break ;;
            2) ACTION="gmakelegacy"; break ;;
            3) ACTION="ninja"; break ;;
            4) ACTION="codelite"; break ;;
            0) cancel; finish; exit "$EXIT_CODE" ;;
            *) printf 'Invalid selection. Please try again.\n' ;;
        esac
    done

    while :; do
        if ! read -r -p "Include the sandbox game project (--build-game)? [Y/N] " answer; then
            cancel
            finish
            exit "$EXIT_CODE"
        fi
        case "$answer" in
            [Yy]|[Yy][Ee][Ss]) BUILD_GAME=1; break ;;
            [Nn]|[Nn][Oo]) break ;;
            *) printf 'Please answer Y or N.\n' ;;
        esac
    done
fi

if (( BUILD_GAME )); then
    "$PREMAKE" --build-game "$ACTION"
else
    "$PREMAKE" "$ACTION"
fi
premake_status=$?
if (( INTERRUPTED )); then
    RESULT="Generation interrupted; project files may be incomplete."
    EXIT_CODE=130
    finish
    exit "$EXIT_CODE"
elif (( premake_status != 0 )); then
    RESULT="Premake project generation failed."
    EXIT_CODE=$premake_status
    finish
    exit "$EXIT_CODE"
fi

printf '\nProject files generated with %s.\n' "$ACTION"
while :; do
    if ! read -r -p "Generate compile_commands.json? [Y] Here, [B] In build, [N] No " answer; then
        cancel
        finish
        exit "$EXIT_CODE"
    fi
    case "$answer" in
        [Yy]|[Yy][Ee][Ss])
            "$PREMAKE" ecc
            ecc_status=$?
            if (( INTERRUPTED )); then
                RESULT="Generation interrupted; generated files may be incomplete."
                EXIT_CODE=130
            elif (( ecc_status != 0 )); then
                RESULT="Project generation succeeded, but compile_commands.json generation failed."
                EXIT_CODE=$ecc_status
            fi
            break
            ;;
        [Bb])
            "$PREMAKE" ecc
            ecc_status=$?
            if (( INTERRUPTED )); then
                RESULT="Generation interrupted; generated files may be incomplete."
                EXIT_CODE=130
            elif (( ecc_status != 0 )); then
                RESULT="Project generation succeeded, but compile_commands.json generation failed."
                EXIT_CODE=$ecc_status
            elif ! mkdir -p build || ! mv -f -- compile_commands.json build/; then
                RESULT="Failed to move compile_commands.json into build/."
                EXIT_CODE=1
            fi
            break
            ;;
        [Nn]|[Nn][Oo]) break ;;
        *) printf 'Please answer Y, B, or N.\n' ;;
    esac
done

finish
exit "$EXIT_CODE"

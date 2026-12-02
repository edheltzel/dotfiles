#!/usr/bin/env bash
set -eo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$DIR"
if [ -z "${DOTFILES_FUNCTIONS_LOADED:-}" ]; then
    . ../scripts/functions.sh
fi

command -v duti >/dev/null 2>&1 || {
    error "duti is not installed"
    exit 1
}

resolve_uti() {
    osascript -l JavaScript \
        -e 'function run(a){ObjC.import("CoreServices");return ObjC.castRefToObject($.UTTypeCreatePreferredIdentifierForTag($.kUTTagClassFilenameExtension,$(a[0]),null)).js}' \
        "${1#.}"
}

info "Setting default applications using duti..."

skipped=()
while read -r fn; do
    bundle_id="${fn#./}"
    while read -r ext; do
        [ -n "$ext" ] || continue
        uti="$(resolve_uti "$ext")"
        if [[ -z "$uti" || "$uti" == dyn.* ]]; then
            skipped+=("$ext ($bundle_id)")
            continue
        fi
        substep_info "Setting default application for $ext ($uti) to $bundle_id..."
        duti -s "$bundle_id" "$uti" all || {
            substep_error "failed to set $ext to $bundle_id"
            exit 1
        }
    done <"$fn"
done < <(find . -mindepth 1 -maxdepth 1 -type f ! -name 'duti.sh' ! -name '*.md')

if [ "${#skipped[@]}" -gt 0 ]; then
    warning "Skipped ${#skipped[@]} extensions with no registered type (set them in Finder: Get Info > Open with > Change All): ${skipped[*]}"
fi

success "Successfully set all default applications."

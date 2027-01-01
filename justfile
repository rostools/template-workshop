@_default:
    just --list --unsorted

# Run all build-related recipes in the justfile
run-all: update-quarto-theme sync-template-files check-all format-md test-all build-all

# List all TODO items in the repository
list-todos:
    grep -R -n \
    --exclude-dir=*_cache \
    --exclude-dir=.git \
    --exclude-dir=.quarto \
    --exclude-dir=_book \
    --exclude-dir=.rumdl_cache \
    --exclude-dir=.vscode \
    --exclude=CHANGELOG.md \
    --exclude=justfile \
    --exclude-dir=_site \
    --exclude-dir=_temp \
    --exclude-dir=template \
    --exclude=copier.yaml \
    --exclude=copier.yaml \
    --exclude=json.code-snippets \
    "TODO" .

# Install or update the prek pre-commit hooks
install-precommit:
    pixi run prek install
    pixi run prek run --all-files
    pixi run prek update

# Update (or add if not present) the Quarto rostools-theme extension
update-quarto-theme:
    quarto update rostools/rostools-theme --no-prompt

# Update files in the template from the Copier parent folder
sync-template-files:
    cp .pre-commit-config.yaml .gitignore .editorconfig CODE_OF_CONDUCT.md 404.qmd template/
    cp .config/typos.toml template/.config/
    mkdir -p template/tools
    cp tools/get-contributors.sh template/tools/
    cp .github/dependabot.yml .github/pull_request_template.md template/.github/
    cp -r _extensions/* "template/{% if for_rostools %}_extensions{% endif %}"
    cp .vscode/json.code-snippets .vscode/extensions.json template/.vscode/

# Check for spelling errors in files
check-spelling:
    uvx typos --config .config/typos.toml

# Check that URLs work
check-urls:
    lychee . --config .config/lychee.toml

# Format Markdown files
format-md:
    # Use both rumdl and panache, for different purposes
    uvx rumdl fmt --silent
    uvx --from panache-cli panache format . --quiet

# Run all check-related recipes
check-all: check-spelling check-urls

# Test template creation with specific parameters: `for_rostools` and `type`
test for_rostools="true" type="r":
    sh ./test-template.sh {{ for_rostools }} {{ type }}

# Test template creation through use of the question approach
test-manual:
    mkdir -p _temp/manual
    rm -rf _temp/manual/test-template
    uvx copier copy -r HEAD . _temp/manual/test-template

# Run all test-related recipes
test-all: (test "true" "general") (test "false" "general") (test "true" "r") (test "false" "r")

# Clean up any leftover and temporary build files
cleanup:
    rm -rf _temp

# Re-build the README file from the Quarto version
build-readme:
    uvx --from quarto quarto render README.qmd --to gfm

# Generate a Quarto include file with the contributors
build-contributors:
    sh ./tools/get-contributors.sh rostools/template-workshop > docs/includes/_contributors.qmd

# Build the website using Quarto
build-website:
    quarto render

# Preview the website with automatic reload on changes
preview-website:
    quarto preview

# Run all build-related recipes
build-all: build-contributors build-website build-readme

# Check for and apply updates from the template
update-from-template:
    uvx copier update --defaults

# Reset repo changes to match the template
reset-from-template:
    uvx copier recopy --defaults

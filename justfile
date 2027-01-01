@_default:
    just --list --unsorted

# Run all build-related recipes in the justfile
run-all: update-quarto-theme sync-template-files format-all check-all test-all build-all format-md

# Format all format-related recipes
format-all: format-md format-justfile

# Run all check-related recipes
check-all: check-spelling check-urls

# Run all test-related recipes
test-all: (test "true" "general") (test "false" "general") (test "true" "r") (test "false" "r")

# Run all build-related recipes
build-all: build-citation build-contributors build-website build-readme

# List all TODO items in the repository
list-todos:
    # `-G` is a negation.
    pixi run rg \
      --hidden \
      -G ".git/*" \
      -G "json.code-snippets" \
      -G "justfile" \
      -G "template/*" \
      -G "CHANGELOG.md" \
      -G "copier.yaml" \
      TODO

# Install or update the prek pre-commit hooks
install-precommit:
    pixi run prek install
    pixi run prek run --all-files
    pixi run prek update

# Update (or add if not present) the Quarto rostools-theme extension
update-quarto-theme:
    pixi run quarto update rostools/rostools-theme --no-prompt

# Update files in the template from the Copier parent folder
sync-template-files:
    cp .gitignore .editorconfig CODE_OF_CONDUCT.md 404.qmd template/
    cp .config/typos.toml template/.config/
    mkdir -p template/tools
    cp tools/get-contributors.sh template/tools/
    cp .github/dependabot.yml .github/pull_request_template.md template/.github/
    cp .vscode/json.code-snippets .vscode/extensions.json template/.vscode/

# Check for spelling errors in files
check-spelling:
    pixi run typos --config .config/typos.toml

# Check that URLs work
check-urls:
    pixi run lychee . --config .config/lychee.toml

# Format Markdown files
format-md:
    # Use both rumdl and panache, for different purposes
    pixi run rumdl fmt --silent
    pixi run panache format . --quiet

# Formats the justfile
format-justfile:
    just --fmt

# Test template creation with specific parameters: `for_rostools` and `type`
test for_rostools="true" type="r":
    sh ./test-template.sh {{ for_rostools }} {{ type }}

# Test template creation through use of the question approach
test-manual:
    mkdir -p _temp/manual
    rm -rf _temp/manual/test-template
    pixi run copier copy -r HEAD . _temp/manual/test-template

# Clean up any leftover and temporary build files
cleanup:
    rm -rf _temp
    rm -rf .quarto _freeze/*

# Re-build the README file from the Quarto version
build-readme:
    pixi run quarto render README.qmd --to gfm

# Generate a Quarto include file with the contributors
build-contributors:
    sh ./tools/get-contributors.sh rostools/template-workshop > docs/includes/_contributors.qmd

# Generate the citation files
build-citation:
    pixi run cffconvert --validate
    pixi run cffconvert --format apalike --outfile docs/includes/_apa-citation.qmd
    pixi run cffconvert --format bibtex --outfile docs/includes/_bibtex-citation.qmd

# Build the website using Quarto
build-website:
    pixi run quarto render

# Preview the website with automatic reload on changes
preview-website:
    pixi run quarto preview

# Check for and apply updates from the template
update-from-template:
    pixi run copier update --defaults

# Reset repo changes to match the template
reset-from-template:
    pixi run copier recopy --defaults

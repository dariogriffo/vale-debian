vale_VERSION=$1
BUILD_VERSION=$2
ARCH=${3:-amd64}  # Default to amd64 if no architecture specified

if [ -z "$vale_VERSION" ] || [ -z "$BUILD_VERSION" ]; then
    echo "Usage: $0 <vale_version> <build_version> [architecture]"
    echo "Example: $0 3.33.1 1 arm64"
    echo "Example: $0 3.33.1 1 all    # Build for all architectures"
    echo "Supported architectures: amd64, arm64, all"
    exit 1
fi

# Map a Debian architecture to upstream's asset suffix. Upstream's Linux
# builds are static Go binaries, so the package has no runtime library
# dependencies and the same file serves every suite.
get_vale_release() {
    local arch=$1
    case "$arch" in
        "amd64") echo "vale_${vale_VERSION}_Linux_64-bit" ;;
        "arm64") echo "vale_${vale_VERSION}_Linux_arm64" ;;
        *) echo "" ;;
    esac
}

# Download and extract one upstream tarball into a directory of its name.
# The tarballs are flat: vale, LICENSE, README.md.
fetch_release() {
    local release=$1
    rm -rf "$release" "${release}.tar.gz"
    if ! wget -q "https://github.com/vale-cli/vale/releases/download/v${vale_VERSION}/${release}.tar.gz"; then
        echo "❌ Failed to download $release"
        return 1
    fi
    mkdir -p "$release"
    if ! tar -xf "${release}.tar.gz" -C "$release"; then
        echo "❌ Failed to extract $release"
        return 1
    fi
    rm -f "${release}.tar.gz"
    if [ ! -f "$release/vale" ]; then
        echo "❌ Unexpected tarball layout: $release/vale not found"
        return 1
    fi
}

# Shell completions come from `vale completion <shell>`. The scripts are the
# same for every architecture, but only an amd64 binary runs on the build
# host, so they are generated once from upstream's amd64 build.
COMPLETIONS_DIR="vale_${vale_VERSION}_completions"
generate_completions() {
    [ -f "$COMPLETIONS_DIR/vale.bash" ] && return 0
    local helper
    helper=$(get_vale_release amd64)
    fetch_release "$helper" || return 1
    mkdir -p "$COMPLETIONS_DIR"
    "$helper/vale" completion bash > "$COMPLETIONS_DIR/vale.bash" &&
    "$helper/vale" completion zsh  > "$COMPLETIONS_DIR/_vale" &&
    "$helper/vale" completion fish > "$COMPLETIONS_DIR/vale.fish" || {
        echo "❌ Failed to generate shell completions"
        return 1
    }
    rm -rf "$helper"
}

# Function to build for a specific architecture
build_architecture() {
    local build_arch=$1
    local release

    release=$(get_vale_release "$build_arch")
    if [ -z "$release" ]; then
        echo "❌ Unsupported architecture: $build_arch"
        echo "Supported architectures: amd64, arm64"
        return 1
    fi

    echo "Building for architecture: $build_arch using $release"

    generate_completions || return 1
    fetch_release "$release" || return 1
    cp "$COMPLETIONS_DIR"/vale.bash "$COMPLETIONS_DIR"/_vale "$COMPLETIONS_DIR"/vale.fish "$release/"

    # One package for every suite: upstream ships one binary per architecture.
    # The fixed ~griffo keeps it below a distro's own build of the same version.
    FULL_VERSION="$vale_VERSION-${BUILD_VERSION}~griffo_${build_arch}"
    echo "  Building $FULL_VERSION"

    if ! docker build . -t "vale-$build_arch" \
        --build-arg vale_VERSION="$vale_VERSION" \
        --build-arg BUILD_VERSION="$BUILD_VERSION" \
        --build-arg FULL_VERSION="$FULL_VERSION" \
        --build-arg ARCH="$build_arch" \
        --build-arg RELEASE="$release"; then
        echo "❌ Failed to build Docker image for $build_arch"
        return 1
    fi

    id="$(docker create "vale-$build_arch")"
    if ! docker cp "$id:/vale_$FULL_VERSION.deb" - > "./vale_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb package for $build_arch"
        return 1
    fi
    docker rm "$id" >/dev/null || true

    if ! tar -xf "./vale_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb contents for $build_arch"
        return 1
    fi

    rm -rf "$release" || true

    echo "✅ Successfully built for $build_arch"
    return 0
}

if [ "$ARCH" = "all" ]; then
    echo "🚀 Building vale $vale_VERSION-$BUILD_VERSION for all supported architectures..."
    echo ""

    # Every Linux architecture upstream publishes
    ARCHITECTURES=("amd64" "arm64")

    for build_arch in "${ARCHITECTURES[@]}"; do
        echo "==========================================="
        echo "Building for architecture: $build_arch"
        echo "==========================================="

        if ! build_architecture "$build_arch"; then
            echo "❌ Failed to build for $build_arch"
            exit 1
        fi
        echo ""
    done

    rm -rf "$COMPLETIONS_DIR"
    echo "🎉 All architectures built successfully!"
    echo "Generated packages:"
    ls -la vale_*.deb
else
    if ! build_architecture "$ARCH"; then
        exit 1
    fi
    rm -rf "$COMPLETIONS_DIR"
fi

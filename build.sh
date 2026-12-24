vale_VERSION=$1
BUILD_VERSION=$2
ARCH=${3:-all}  # Default to every architecture

./build_debian.sh $1 $2 $ARCH
./build_src.sh $1 $2

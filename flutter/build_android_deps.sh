#!/bin/bash

set -e -o pipefail

ANDROID_ABI=$1

# Build RustViewer dependencies for Android using vcpkg.json
# Required:
#   1. set VCPKG_ROOT / ANDROID_NDK_HOME path environment variables
#   2. vcpkg initialized
#   3. ndk, version: r25c or newer

if [ -z "${ANDROID_NDK_HOME}" ]; then
	echo "ERROR: Please set ANDROID_NDK_HOME environment variable" 1>&2
	exit 1
fi

if [ -z "${VCPKG_ROOT}" ]; then
	echo "ERROR: Please set VCPKG_ROOT environment variable" 1>&2
	exit 1
fi

case "${ANDROID_ABI}" in
arm64-v8a)
	VCPKG_TARGET=arm64-android
	;;
armeabi-v7a)
	VCPKG_TARGET=arm-neon-android
	;;
x86_64)
	VCPKG_TARGET=x64-android
	;;
x86)
	VCPKG_TARGET=x86-android
	;;
*)
	echo "Usage: build_android_deps.sh <arm64-v8a|armeabi-v7a|x86_64|x86>" 1>&2
	exit 1
	;;
esac

# Get directory of this script

SCRIPTDIR="$(readlink -f "$0")"
SCRIPTDIR="$(dirname "${SCRIPTDIR}")"

# Check if vcpkg.json is one level up - in RustViewer project root

if [ ! -f "${SCRIPTDIR}/../vcpkg.json" ]; then
	echo "ERROR: Can not find vcpkg.json in RustViewer top-level directory" 1>&2
	exit 1
fi

echo "INFO: Building and install vcpkg dependencies for Android ${ANDROID_ABI} ..."

pushd "${SCRIPTDIR}/.."

if [[ ${RUSTVIEWER_ANDROID_SOFTWARE_CODECS:-0} == 1 ]]; then
	"${VCPKG_ROOT}/vcpkg" install --classic \
		--triplet "${VCPKG_TARGET}" \
		--x-install-root="${VCPKG_ROOT}/installed" \
		--overlay-ports="$PWD/res/vcpkg" --overlay-triplets="$PWD/res/vcpkg-triplets" \
		aom cpu-features libjpeg-turbo libvpx libyuv opus
else
	"${VCPKG_ROOT}/vcpkg" install \
		--triplet "${VCPKG_TARGET}" \
		--x-install-root="${VCPKG_ROOT}/installed"
fi

popd

echo "INFO: Completed building vcpkg dependencies for Android ${ANDROID_ABI}"

if [ "${ANDROID_ABI}" = 'armeabi-v7a' ]; then
	# Symlink arm-neon-android to arm-android because cargo-ndk does not
	# understand NEON suffix.

	if [ -d "${VCPKG_ROOT}/installed/arm-neon-android" ]; then
		echo 'INFO: Symlinking arm-neon-android to arm-android'

		arm_triplet="${VCPKG_ROOT}/installed/arm-neon-android"
		arm_alias="${VCPKG_ROOT}/installed/arm-android"
		if [[ ! "$arm_alias" -ef "$arm_triplet" ]]; then
			if [[ -e "$arm_alias" || -L "$arm_alias" ]]; then
				echo "Unexpected ARM triplet at $arm_alias" >&2
				exit 1
			fi
			ln -s "$arm_triplet" "$arm_alias"
		fi

		echo 'INFO: Symlinked arm-neon-android to arm-android'
	else
		echo "Missing installed vcpkg triplet: ${VCPKG_ROOT}/installed/arm-neon-android" >&2
		exit 1
	fi
fi

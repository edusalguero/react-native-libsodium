#!/bin/bash

# get current dir of the build script
script_dir=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )
cd $script_dir

source_file='libsodium-1.0.22-stable.tar.gz'
source_dir='libsodium-stable'
build_dir='build'

# download and verify the source
# The -stable tarball is re-rolled upstream (same sources, new bytes and a new
# signature), so fetch its signature alongside it; trust comes from the pinned
# public key in libsodium.org.minisign.pub.
rm -f $source_file $source_file.minisig
curl -fsS https://download.libsodium.org/libsodium/releases/$source_file > $source_file || exit 1
curl -fsS https://download.libsodium.org/libsodium/releases/$source_file.minisig > $source_file.minisig || exit 1
minisign -Vm $source_file -p libsodium.org.minisign.pub || exit 1

# extract source from previous builds
rm -rf $source_dir
# extract tar
tar -xzf $source_file
cd $source_dir

current_platform=`uname`

if [ "$current_platform" == 'Darwin' ]; then
  LIBSODIUM_MINIMAL_BUILD=1 IOS_VERSION_MIN=15.1.0 dist-build/apple-xcframework.sh
fi

NDK_PLATFORM=android-21 dist-build/android-armv7-a.sh
NDK_PLATFORM=android-21 dist-build/android-armv8-a.sh
NDK_PLATFORM=android-21 dist-build/android-x86.sh
NDK_PLATFORM=android-21 dist-build/android-x86_64.sh

cd ..

# move compiled libraries
mkdir -p $build_dir
rm -rf $build_dir/*

if [ "$current_platform" == 'Darwin' ]; then
  mv $source_dir/libsodium-apple $build_dir/
fi

for dir in $source_dir/libsodium-android-*
do
  mv $dir $build_dir/
done

# create library archive
tar -cvzf build.tgz $build_dir

# cleanup downloaded source
rm $source_file $source_file.minisig
rm -rf $source_dir
PKG_CODE="SSTzlib"
VERSION="1.3.2"
URL="https://github.com/madler/zlib/releases/download/v${VERSION}/zlib-${VERSION}.tar.gz"
SHA256="bb329a0a2cd0274d05519d61c667c062e06990d72e125ee2dfa8de64f0119d16"

build_zlib() {
    banner "Building: zlib ${VERSION}"
    local dest="${STAGING}/zlib"
    rm -rf "$dest" "${WORK}/zlib-${VERSION}"

    download "${URL}" "${SOURCES}/zlib-${VERSION}.tar.gz" || return 1
    verify_sha256 "${SOURCES}/zlib-${VERSION}.tar.gz" "${SHA256}" || return 1
    tar -xf "${SOURCES}/zlib-${VERSION}.tar.gz" -C "$WORK" || return 1

    # zlib uses a non-standard configure; needs special handling
    cd "${WORK}/zlib-${VERSION}" || return 1
    export CC="${CC}"
    export AR="${AR}"
    export RANLIB="${RANLIB}"
    # zlib's non-standard configure reads CC/CFLAGS/LDFLAGS from the environment.
    # CPPFLAGS folded into CFLAGS because zlib's configure has no CPPFLAGS support.
    # COMMON_LIBS kept in LDFLAGS because zlib's Makefile links with
    # $(CC) $(CFLAGS) $(LDFLAGS) and has no $(LIBS) variable for -l flags.
    export CFLAGS="${COMMON_CFLAGS} ${COMMON_CPPFLAGS}"
    export LDFLAGS="${COMMON_LDFLAGS} ${COMMON_LIBS}"
    export LDSHARED="${CC} -shared -Wl,-h,libz.so.1"

    log "  Configuring zlib..."
    ./configure --prefix="${PREFIX}" --shared \
        > "${LOGS}/zlib-configure.log" 2>&1 \
    || { log "  zlib configure FAILED:"; tail -30 "${LOGS}/zlib-configure.log"; return 1; }

    log "  Building zlib..."
    logged_make "${LOGS}/zlib-make.log" -j"${NPROC}" || return 1

    log "  Installing zlib..."
    logged_make "${LOGS}/zlib-install.log" install DESTDIR="${dest}" || return 1

    unset LDSHARED
    # Restore variables that were exported for zlib's non-standard configure
    CC="${CROSS_PREFIX}/bin/${TARGET}-gcc"
    AR="${CROSS_PREFIX}/bin/${TARGET}-ar"
    RANLIB="${CROSS_PREFIX}/bin/${TARGET}-ranlib"
    export -n CC AR RANLIB CFLAGS LDFLAGS 2>/dev/null || true

    # Stage the shared library, headers and metadata for downstream builds.
    local sysroot_prefix="${SYSROOT}${PREFIX}"
    mkdir -p "${sysroot_prefix}/lib/pkgconfig" "${sysroot_prefix}/include" || return 1
    cp -pP "${dest}${PREFIX}/lib"/libz.* "${sysroot_prefix}/lib/" || return 1
    cp -p "${dest}${PREFIX}/include/zlib.h" "${dest}${PREFIX}/include/zconf.h" \
        "${sysroot_prefix}/include/" || return 1
    cp -p "${dest}${PREFIX}/lib/pkgconfig/zlib.pc" "${sysroot_prefix}/lib/pkgconfig/" || return 1

    pkg_staging "${PKG_CODE}" "${VERSION}" "${dest}" "${PACKAGES_DIR}/zlib"
}

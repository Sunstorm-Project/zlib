# Zlib testing

The first Sunstorm package installed on an emulated SPARCstation 4
running Solaris 7. The package smoke test verified the installed library,
development metadata, and exported symbols. A client linked against
the installed library reported version 1.3.2 and round-tripped data
through `compress` and `uncompress`.

After installing the package, run the smoke test with the Solaris shell
and compile the client with native GCC.

```sh
sh recipes/zlib/test.sh
gcc -I/opt/sst/include -L/opt/sst/lib -Wl,-R,/opt/sst/lib \
    -o zlib-smoke tests/zlib-smoke.c -lz
./zlib-smoke
```

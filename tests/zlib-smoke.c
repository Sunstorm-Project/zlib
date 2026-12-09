#include <stdio.h>
#include <string.h>
#include <zlib.h>

int main(void)
{
    const unsigned char input[] = "Sunstorm zlib round trip";
    unsigned char compressed[128];
    unsigned char output[sizeof input];
    uLongf compressed_size = sizeof compressed;
    uLongf output_size = sizeof output;

    if (strcmp(zlibVersion(), "1.3.2") != 0 ||
        compress(compressed, &compressed_size, input, sizeof input) != Z_OK ||
        uncompress(output, &output_size, compressed, compressed_size) != Z_OK ||
        output_size != sizeof input || memcmp(input, output, sizeof input) != 0)
        return 1;
    puts("PASS: zlib 1.3.2 shared-library round trip");
    return 0;
}

#import "../../../index.typ": template, tufted
#show: template.with(
  title: "CS50x Week 4 · Memory",
  description: "十六进制与地址、指针运算、真实字符串 char *、动态内存分配（malloc/free/Valgrind）、栈与堆、二进制文件 I/O 与 Problem Set 4 题解。",
  date: datetime(year: 2026, month: 7, day: 30),
  category: "CS Courses",
  tags: ("CS50x",),
)

= Memory

== Hexadecimal and Addresses

#html.div(class: "marginnote margin-figure")[
  #image("pointer_arrow.png", width: 100%, alt: "A pointer conceptually drawn as an arrow referencing a memory address")
  #par[A pointer stores a memory address—conceptually an arrow to `n = 50`.]
]

Hexadecimal (base-16, using digits `0`–`9` and `A`–`F`) maps cleanly onto binary because every single hexadecimal digit represents exactly 4 bits (a nibble), and two digits (`0x00` through `0xff`) represent one byte (`0`–`255`). This makes hexadecimal the natural notation for both RGB color channels and memory addresses.

Two fundamental unary operators bridge values and addresses in C:

- `&` (*address-of operator*): returns the memory address of a variable.
- `*` (*dereference operator*): goes to the memory address stored in a pointer and reads or modifies the value living there.

```c
#include <stdio.h>

int main(void)
{
    int n = 50;
    int *p = &n;
    printf("address: %p\n", (void *) p);
    printf("value:   %i\n", *p);
}
```

== Strings as `char *` and Pointer Arithmetic

#html.div(class: "marginnote margin-figure")[
  #image("string_pointer.png", width: 100%, alt: "char pointer pointing to the first character of HI! in memory")
  #par[`char *s` points to the first byte `'H'`; `'\0'` marks where the string ends.]
]

Removing CS50's training wheels reveals what `string` really is in `<cs50.h>`:

```c
typedef char *string;
```

A string variable holds only the address of its *first character*. Because characters sit sequentially in memory until the NUL terminator `'\0'`, `s[i]` is syntactic sugar for `*(s + i)`:

- Comparing `s == t` compares two *addresses*, not the characters stored at those addresses—which is why `strcmp(s, t)` is required.
- Assigning `char *t = s;` copies only the pointer (creating an alias to the same bytes), so mutating `t[0]` also mutates `s[0]`.

== Dynamic Memory Allocation and Valgrind

To create an independent copy of a string or allocate buffers whose size is only known at runtime, we request memory from the *heap* via `malloc` and release it with `free` (both in `<stdlib.h>`):

```c
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int main(void)
{
    char *s = "hi!";
    char *t = malloc(strlen(s) + 1);
    if (t == NULL)
    {
        return 1;
    }

    strcpy(t, s);
    if (strlen(t) > 0)
    {
        t[0] = toupper(t[0]);
    }

    printf("s: %s\n", s);
    printf("t: %s\n", t);
    free(t);
    return 0;
}
```

- Always check whether `malloc` returned `NULL` before dereferencing.
- Never read uninitialized memory (*garbage values*) or write past the end of an allocation (*buffer overflow*).
- Run `valgrind ./program` to detect memory leaks, invalid reads/writes, and uninitialized values.

== Memory Layout: Stack, Heap, and Passing by Reference

#html.div(class: "marginnote margin-figure")[
  #image("memory_layout_heap_stack.png", width: 100%, alt: "Virtual memory layout showing machine code, globals, heap, and stack")
  #par[Virtual memory layout: machine code, globals, downward-growing heap, and upward-growing stack.]
]

A running C process organizes its virtual address space into regions: machine code, global variables, the *heap* (growing downward/upward dynamically via `malloc`), and the *stack* (holding local variables and function call frames).

#html.div(class: "marginnote margin-figure")[
  #image("swap_by_reference.png", width: 100%, alt: "Passing addresses of x and y from main to swap")
  #par[Passing `&x` and `&y` lets `swap` mutate values in `main`'s stack frame.]
]

Because C passes arguments *by value*, swapping two integers inside a helper function requires passing their addresses (`int *a, int *b`) so `swap` can mutate the caller's variables directly:

```c
void swap(int *a, int *b)
{
    int tmp = *a;
    *a = *b;
    *b = tmp;
}
```

== Binary File I/O

Standard C `<stdio.h>` treats files through `FILE *` handles opened with `fopen` and closed with `fclose`:

- For raw binary formats—such as 44-byte WAV headers, 24-bit BMP pixel arrays, or 512-byte FAT blocks on a camera memory card—we use `fread(ptr, size, count, stream)` and `fwrite(ptr, size, count, stream)` together with fixed-width integer types (`uint8_t`, `int16_t` from `<stdint.h>`).
- Checking the return values of `fopen`, `fread`, `fwrite`, and `fclose` prevents silent corruption and file-descriptor leaks.
- In CS50's *Recover* problem set, the camera JPEGs on the forensic card image are identified by a 4-byte SOI + APP marker prefix: `0xff 0xd8 0xff`, followed by a fourth byte in `0xe0`–`0xef` (`(buffer[3] & 0xf0) == 0xe0`). (More generally, the JPEG standard allows other markers such as `0xdb` immediately after `0xff 0xd8`.)

== Problem set

=== `volume/volume.c`

```c
// Modifies the volume of an audio file

#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

// Number of bytes in .wav header
const int HEADER_SIZE = 44;
uint8_t header[HEADER_SIZE];
int16_t buffer;

int main(int argc, char *argv[])
{
    // Check command-line arguments
    if (argc != 4)
    {
        printf("Usage: ./volume input.wav output.wav factor\n");
        return 1;
    }

    // Open files and determine scaling factor
    FILE *input = fopen(argv[1], "rb");
    if (input == NULL)
    {
        printf("Could not open file.\n");
        return 1;
    }

    FILE *output = fopen(argv[2], "wb");
    if (output == NULL)
    {
        printf("Could not open file.\n");
        return 1;
    }

    float factor = atof(argv[3]);

    // TODO: Copy header from input file to output file
    if (fread(header, HEADER_SIZE, 1, input) != 0)
    {
        fwrite(header, HEADER_SIZE, 1, output);
    }else{
        printf("Could not read WAV header.\n");
    fclose(input);
    fclose(output);
    return 1;
    }

    // TODO: Read samples from input file and write updated data to output file
    while (fread(&buffer, sizeof(int16_t), 1, input) == 1)
{
    // Update volume of sample
    buffer *= factor;

    // Write updated sample to new file
    fwrite(&buffer, sizeof(int16_t), 1, output);
}

    // Close files
    fclose(input);
    fclose(output);
}
```

=== `filter-less/helpers.c`

```c
#include <math.h>
#include "helpers.h"

// Convert image to grayscale
void grayscale(int height, int width, RGBTRIPLE image[height][width])
{
    for (int i = 0; i < height; i++)
    {
        for (int j = 0; j < width; j++)
        {
            // Take average of red, green, and blue
            BYTE red = image[i][j].rgbtRed;
            BYTE blue = image[i][j].rgbtBlue;
            BYTE green = image[i][j].rgbtGreen;

            BYTE ave = round((red + blue + green)/ 3.0);

            image[i][j].rgbtRed = ave;
            image[i][j].rgbtBlue = ave;
            image[i][j].rgbtGreen = ave;

            // Update pixel values
        }
    }
    return;
}

// Convert image to sepia
void sepia(int height, int width, RGBTRIPLE image[height][width])
{
    for (int i = 0; i < height; i++)
    {
        for (int j = 0; j < width; j++)
        {
            // Take average of red, green, and blue
            BYTE originalRed = image[i][j].rgbtRed;
            BYTE originalBlue = image[i][j].rgbtBlue;
            BYTE originalGreen = image[i][j].rgbtGreen;

            int sepiaRed = round(0.393 * originalRed
                + 0.769 * originalGreen
                + 0.189 * originalBlue);

            int sepiaGreen = round(0.349 * originalRed
                + 0.686 * originalGreen
                + 0.168 * originalBlue);

            int sepiaBlue = round(0.272 * originalRed
                + 0.534 * originalGreen
                + 0.131 * originalBlue);

            // Update pixel values

            if(sepiaRed > 255){
                image[i][j].rgbtRed = 255;
            }else{
                image[i][j].rgbtRed = sepiaRed;
            }

            if(sepiaBlue > 255){
                image[i][j].rgbtBlue = 255;
            }else{
                image[i][j].rgbtBlue = sepiaBlue;
            }

            if(sepiaGreen > 255){
                image[i][j].rgbtGreen = 255;
            }else{
                image[i][j].rgbtGreen = sepiaGreen;
            }
        }
    }
    return;
}

// Reflect image horizontally
    void reflect(int height, int width, RGBTRIPLE image[height][width])
{
    // Loop over all pixels
    for (int i = 0; i < height; i++)
    {
        for (int j = 0; j < width/2; j++)
        {
            // Swap pixels
            int end = width - j -1;
            BYTE tempRed = image[i][end].rgbtRed;
            BYTE tempBlue = image[i][end].rgbtBlue;
            BYTE tempGreen = image[i][end].rgbtGreen;

            image[i][end].rgbtRed = image[i][j].rgbtRed;
            image[i][end].rgbtBlue = image[i][j].rgbtBlue;
            image[i][end].rgbtGreen = image[i][j].rgbtGreen;

            image[i][j].rgbtRed = tempRed;
            image[i][j].rgbtBlue = tempBlue;
            image[i][j].rgbtGreen = tempGreen;
        }
    }
    return;
}


// Blur image
void blur(int height, int width, RGBTRIPLE image[height][width])
{
    // Create a copy of image
    RGBTRIPLE copy[height][width];
    for (int i = 0; i < height; i++)
    {
        for (int j = 0; j < width; j++)
        {
            copy[i][j] = image[i][j];
        }
    }

    //blur the original image
    for (int i = 0; i < height; i++)
    {
        for (int j = 0; j < width; j++)
        {
            int left = j -1;
            int right = j +1;
            if(left < 0){
                left = 0;
            }
            if(right >= width){
                right = width -1;
            }

            int upper = i -1;
            int lower = i +1;
            if(upper < 0){
                upper = 0;
            }
            if(lower >= height){
                lower = height -1;
            }

            int sumRed = 0;
            int sumBlue = 0;
            int sumGreen = 0;
            int num = 0;
            for(int x = upper; x <= lower; x ++){
                for(int y = left; y <= right; y ++){
                    sumRed += copy[x][y].rgbtRed;
                    sumBlue += copy[x][y].rgbtBlue;
                    sumGreen += copy[x][y].rgbtGreen;
                    num ++;
                }
            }

            image[i][j].rgbtRed = round(sumRed/(double)num);
            image[i][j].rgbtBlue = round(sumBlue/(double)num);
            image[i][j].rgbtGreen = round(sumGreen/(double)num);
        }
    }
}
```

=== `filter-more/helpers.c`

```c
#include "helpers.h"
#include <math.h>

// Convert image to grayscale
void grayscale(int height, int width, RGBTRIPLE image[height][width])
{
    for (int i = 0; i < height; i++)
    {
        for (int j = 0; j < width; j++)
        {
            // Take average of red, green, and blue
            BYTE red = image[i][j].rgbtRed;
            BYTE blue = image[i][j].rgbtBlue;
            BYTE green = image[i][j].rgbtGreen;

            BYTE ave = round((red + blue + green)/ 3.0);

            image[i][j].rgbtRed = ave;
            image[i][j].rgbtBlue = ave;
            image[i][j].rgbtGreen = ave;

            // Update pixel values
        }
    }
    return;
}

// Reflect image horizontally
void reflect(int height, int width, RGBTRIPLE image[height][width])
{
    for (int i = 0; i < height; i++)
    {
        for (int j = 0; j < width/2; j++)
        {
            // Swap pixels
            int end = width - j -1;
            BYTE tempRed = image[i][end].rgbtRed;
            BYTE tempBlue = image[i][end].rgbtBlue;
            BYTE tempGreen = image[i][end].rgbtGreen;

            image[i][end].rgbtRed = image[i][j].rgbtRed;
            image[i][end].rgbtBlue = image[i][j].rgbtBlue;
            image[i][end].rgbtGreen = image[i][j].rgbtGreen;

            image[i][j].rgbtRed = tempRed;
            image[i][j].rgbtBlue = tempBlue;
            image[i][j].rgbtGreen = tempGreen;
        }
    }
    return;
}

// Blur image
void blur(int height, int width, RGBTRIPLE image[height][width])
{
    RGBTRIPLE copy[height][width];
    for (int i = 0; i < height; i++)
    {
        for (int j = 0; j < width; j++)
        {
            copy[i][j] = image[i][j];
        }
    }

    //blur the original image
    for (int i = 0; i < height; i++)
    {
        for (int j = 0; j < width; j++)
        {
            int left = j -1;
            int right = j +1;
            if(left < 0){
                left = 0;
            }
            if(right >= width){
                right = width -1;
            }

            int upper = i -1;
            int lower = i +1;
            if(upper < 0){
                upper = 0;
            }
            if(lower >= height){
                lower = height -1;
            }

            int sumRed = 0;
            int sumBlue = 0;
            int sumGreen = 0;
            int num = 0;
            for(int x = upper; x <= lower; x ++){
                for(int y = left; y <= right; y ++){
                    sumRed += copy[x][y].rgbtRed;
                    sumBlue += copy[x][y].rgbtBlue;
                    sumGreen += copy[x][y].rgbtGreen;
                    num ++;
                }
            }

            image[i][j].rgbtRed = round(sumRed/(double)num);
            image[i][j].rgbtBlue = round(sumBlue/(double)num);
            image[i][j].rgbtGreen = round(sumGreen/(double)num);
        }
    }
    return;
}

// Detect edges
void edges(int height, int width, RGBTRIPLE image[height][width])
{
    // Copy original image
    RGBTRIPLE copy[height][width];

    for (int i = 0; i < height; i++)
    {
        for (int j = 0; j < width; j++)
        {
            copy[i][j] = image[i][j];
        }
    }

    int Gx[3][3] =
    {
        {-1, 0, 1},
        {-2, 0, 2},
        {-1, 0, 1}
    };

    int Gy[3][3] =
    {
        {-1, -2, -1},
        {0, 0, 0},
        {1, 2, 1}
    };

    // Process every pixel, including border pixels
    for (int i = 0; i < height; i++)
    {
        for (int j = 0; j < width; j++)
        {
            int redGx = 0;
            int greenGx = 0;
            int blueGx = 0;

            int redGy = 0;
            int greenGy = 0;
            int blueGy = 0;

            // Visit the surrounding 3 x 3 area
            for (int rowOffset = -1; rowOffset <= 1; rowOffset++)
            {
                for (int columnOffset = -1; columnOffset <= 1; columnOffset++)
                {
                    int row = i + rowOffset;
                    int column = j + columnOffset;

                    // Pixels outside the image are black
                    if (row < 0 || row >= height ||
                        column < 0 || column >= width)
                    {
                        continue;
                    }

                    int kernelRow = rowOffset + 1;
                    int kernelColumn = columnOffset + 1;

                    redGx += copy[row][column].rgbtRed
                             * Gx[kernelRow][kernelColumn];
                    greenGx += copy[row][column].rgbtGreen
                               * Gx[kernelRow][kernelColumn];
                    blueGx += copy[row][column].rgbtBlue
                              * Gx[kernelRow][kernelColumn];

                    redGy += copy[row][column].rgbtRed
                             * Gy[kernelRow][kernelColumn];
                    greenGy += copy[row][column].rgbtGreen
                               * Gy[kernelRow][kernelColumn];
                    blueGy += copy[row][column].rgbtBlue
                              * Gy[kernelRow][kernelColumn];
                }
            }

            int red = round(sqrt(redGx * redGx + redGy * redGy));
            int green = round(sqrt(greenGx * greenGx + greenGy * greenGy));
            int blue = round(sqrt(blueGx * blueGx + blueGy * blueGy));

            if (red > 255)
            {
                red = 255;
            }

            if (green > 255)
            {
                green = 255;
            }

            if (blue > 255)
            {
                blue = 255;
            }

            image[i][j].rgbtRed = red;
            image[i][j].rgbtGreen = green;
            image[i][j].rgbtBlue = blue;
        }
    }

    return;
}
```

=== `recover/recover.c`

```c
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int main(int argc, char *argv[])
{
    // Accept a single command-line argument
    if (argc != 2)
    {
        printf("Usage: ./recover FILE\n");
        return 1;
    }

    // Open the memory card
    FILE *card = fopen(argv[1], "rb");
    if (card == NULL)
    {
        perror(argv[1]);
        return 1;
    }

    // Create a buffer for a block of data
    uint8_t buffer[512];

    // While there's still data left to read from the memory card
    unsigned int num = 0;
    FILE *output = NULL;
    while (fread(buffer, 1, 512, card) == 512)
    {
        // Create JPEGs from the data
        int is_jpeg_header = buffer[0] == 0xff && buffer[1] == 0xd8 && buffer[2] == 0xff &&
                             (buffer[3] & 0xf0) == 0xe0;

        if (is_jpeg_header)
        {
            /* 发现新 JPEG，先关闭上一个文件。 */
            if (output != NULL)
            {
                if (fclose(output) == EOF)
                {
                    perror("fclose");
                    fclose(card);
                    return 1;
                }

                output = NULL;
            }

            char outputname[64] = {0};
            int length = snprintf(outputname, sizeof outputname, "%03u.jpg", num);

            if (length < 0 || length > strlen(outputname))
            {
                fclose(card);
                return 1;
            }

            output = fopen(outputname, "wb");

            if (output == NULL)
            {
                perror(outputname);
                fclose(card);
                return 1;
            }
            printf("Creating %s\n", outputname);
            num++;
        }

        // 找到文件头后，后续数据持续写入当前 JPEG。
        if (output != NULL)
        {
            size_t written = fwrite(buffer, 1, 512, output);
            if (written != 512)
            {
                perror("fwrite");
                fclose(output);
                fclose(card);
                return 1;
            }
        }
    }

    if (ferror(card))
    {
        perror("fread");

        if (output != NULL)
        {
            fclose(output);
        }

        fclose(card);
        return 1;
    }
    if (output != NULL)
    {
        if (fclose(output) == EOF)
        {
            perror("fclose output");
            fclose(card);
            return 1;
        }
    }
    if (fclose(card) == EOF)
    {
        perror("fclose card");
        return 1;
    }
    return 0;
}
```

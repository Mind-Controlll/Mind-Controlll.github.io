#import "../../../index.typ": template, tufted
#show: template.with(
  title: "CS50x Week 2 · Arrays",
  description: "编译四阶段、调试工具、内存与数组、字符串底层表示、命令行参数与 Problem Set 2 题解。",
  date: datetime(year: 2026, month: 7, day: 22),
  category: "CS Courses",
  tags: ("CS50x",),
)

= Arrays

== Compiling

When we run `make hello`, the build system actually invokes a compiler such as `clang` under the hood. Compiling source code into machine code is not a single monolithic step, but a pipeline of four stages:

- *Preprocessing*: directives starting with `#` (such as `#include <stdio.h>` or `#define`) are expanded so the compiler sees the full declarations before translation.
- *Compiling*: the preprocessed C source code is translated into *assembly code*, a human-readable representation of low-level CPU instructions.
- *Assembling*: the assembler translates assembly instructions into *machine code* (binary object files containing ones and zeros).
- *Linking*: the linker combines our compiled object code with precompiled libraries (such as `stdio` and `cs50`) into a single executable binary.

If we invoke `clang` directly when using the CS50 library, we must link against `-lcs50`:

```bash
clang -o hello hello.c -lcs50
```

== Debugging

#html.div(class: "marginnote margin-figure")[
  #image("debugging_breakpoint.png", width: 100%, alt: "Setting a breakpoint in VS Code with debug50")
  #par[Setting a breakpoint and inspecting variables in `debug50`.]
]

Even small logic mistakes can produce wrong outputs without triggering a compiler error. Three practical tools help isolate bugs systematically:

- `printf`: printing intermediate variable values to inspect runtime state.
- `debug50`: CS50's graphical debugger (a wrapper around GDB in VS Code) that lets us set *breakpoints*, step over/into functions line by line, and watch local variables change in real time.
- *Rubber duck debugging*: explaining the program's execution step by step out loud often exposes flawed assumptions immediately.

== Memory and Arrays

#html.div(class: "marginnote margin-figure")[
  #image("scores_in_memory.png", width: 100%, alt: "Contiguous integer array stored back-to-back in RAM")
  #par[Three 4-byte `int` elements (`scores[0..2]`) stored contiguously in RAM.]
]

Computer memory (RAM) can be viewed as a large contiguous grid of numbered bytes. Each C data type occupies a fixed number of bytes on 64-bit Linux:

```text
bool    1 byte
char    1 byte
int     4 bytes
float   4 bytes
long    8 bytes
double  8 bytes
```

An *array* stores a sequence of values of the same type back-to-back in contiguous memory. Contiguous layout allows constant-time indexing (`scores[0]`, `scores[1]`, `scores[2]`):

```c
#include <cs50.h>
#include <stdio.h>

const int N = 3;

float average(int length, int array[]);

int main(void)
{
    int scores[N];
    for (int i = 0; i < N; i++)
    {
        scores[i] = get_int("Score: ");
    }

    printf("Average: %f\n", average(N, scores));
}

float average(int length, int array[])
{
    int sum = 0;
    for (int i = 0; i < length; i++)
    {
        sum += array[i];
    }
    return sum / (float) length;
}
```

Notice that C arrays do not carry their own length at runtime, so we pass `length` alongside the array parameter.

== Strings

#html.div(class: "marginnote margin-figure")[
  #image("string_nul_terminator.png", width: 100%, alt: "String HI! stored in four consecutive bytes ending with NUL terminator")
  #par[`"HI!"` occupies 4 bytes in memory, terminated by the NUL byte `'\0'`.]
]

In C, a `string` is simply an array of `char` terminated by a special *NUL character* (`'\0'`, a byte of eight zero bits). Because of this sentinel byte, a 3-character string like `"HI!"` occupies 4 bytes in memory (`'H'`, `'I'`, `'!'`, `'\0'`).

- Calling `strlen(s)` from `<string.h>` walks forward until it encounters `'\0'`.
- Caching `int n = strlen(s);` before a loop avoids recomputing the string length on every iteration.
- Character classification and conversion helpers in `<ctype.h>` (`isalpha`, `isdigit`, `islower`, `isupper`, `tolower`, `toupper`) make text processing cleaner and safer than raw ASCII arithmetic.
- Because ASCII encodes `'A'`–`'Z'` (`65`–`90`) and `'a'`–`'z'` (`97`–`122`) contiguously, subtracting `'A'` or `'a'` maps letters cleanly into alphabetical indices `0`–`25`.

== Command-Line Arguments and Exit Status

Instead of prompting interactively with `get_string`, programs can receive arguments directly from the terminal by declaring `main` with `argc` (argument count) and `argv` (argument vector, an array of strings):

```c
#include <cs50.h>
#include <stdio.h>

int main(int argc, string argv[])
{
    if (argc != 2)
    {
        printf("Missing command-line argument\n");
        return 1;
    }
    printf("hello, %s\n", argv[1]);
    return 0;
}
```

- `argv[0]` is the name of the invoked program itself (for example, `./greet`).
- Returning `0` from `main` signals normal completion; returning a non-zero exit status (such as `1`) signals an error to the shell (inspectable via `echo $?`).

== Cryptography

Simple classical ciphers illustrate how strings, modular arithmetic, and command-line arguments work together:

- *Plaintext* is the original message; *ciphertext* is the encrypted output; a *key* parameterizes the transformation.
- In a *Caesar cipher*, each alphabetical index $p_i in [0, 25]$ shifts cyclically by key $k$:

$ c_i = (p_i + k) mod 26 $

- In a *substitution cipher*, the key is a 26-letter permutation mapping each alphabetical index directly to its replacement character while preserving case and leaving non-alphabetic characters unchanged.

== Problem set

=== `scrabble/scrabble.c`

```c
#include <cs50.h>
#include <stdio.h>
#include <string.h>
#include <ctype.h>

int sum(string str);

int main(void){
    string str1 = get_string("Player 1:");
    string str2 = get_string("Player 2:");
    int sum1 = sum(str1);
    int sum2 = sum(str2);
    if(sum1 > sum2){
        printf("Player 1 wins!\n");
    }else if(sum1 == sum2){
        printf("Tie!\n");
    }else{
        printf("Player 2 wins!\n");
    }
}

int sum(string str){
    int sum = 0;
    int n = strlen(str);
    for(int i = 0; i < n; i ++){
        if(islower(str[i])){
            str[i] = toupper(str[i]);
        }
        if(str[i] == 'A' || str[i] == 'E' || str[i] == 'I' || str[i] == 'L' || str[i] == 'N' || str[i] == 'O' || str[i] == 'R' || str[i] == 'S' || str[i] == 'T' || str[i] == 'U'){
            sum += 1;
        }else if(str[i] == 'D' || str[i] == 'G'){
            sum += 2;
        }else if(str[i] == 'B' || str[i] == 'C' || str[i] == 'M' || str[i] == 'P'){
            sum += 3;
        }else if(str[i] == 'F' || str[i] == 'H' || str[i] == 'V' || str[i] == 'W' || str[i] == 'Y'){
            sum += 4;
        }else if(str[i] == 'K'){
            sum += 5;
        }else if(str[i] == 'J' || str[i] == 'X'){
            sum += 8;
        }else if (str[i] == 'Q' || str[i] == 'Z'){
            sum += 10;
        }
    }
    return sum;
}
```

=== `readability/readability.c`

```c
#include <cs50.h>
#include <ctype.h>
#include <string.h>
#include <stdio.h>

int getL(string str){
    int n = strlen(str);
    int len = 0;
    for(int i = 0; i < n;  i++){
        if ((str[i] >= 'a' && str[i] <= 'z') || (str[i] >= 'A' && str[i] <= 'Z')){
            len ++;
        }
    }
    return len;
}

int getW(string str){
    int n = strlen(str);
    int sum = 0;
    for(int i = 0; i < n; i ++){
        if(str[i] == ' '){
            sum ++;
        }
    }
    return sum +1;
}

int getS(string str){
    int n = strlen(str);
    int sum = 0;
    for(int i = 0; i < n; i ++){
        if(str[i] == '.' || str[i] == '!' || str[i] == '?'){
            sum ++;
        }
    }
    return sum;
}


int main(void){
    string str = get_string("Text:");
    int l = getL(str);
    int w = getW(str);
    int s = getS(str);
    float L = ((float)l/w) * 100;
    float S = ((float)s/w) * 100;
    int idx = (int)((0.0588 * L - 0.296 * S - 15.8) + 0.5);
    if(idx < 1){
        printf("Before Grade 1\n");
    }else if(idx >= 1 && idx < 16){
        printf("Grade %i\n", idx);
    }else{
        printf("Grade 16+\n");
    }
}
```

=== `caesar/caesar.c`

```c
#include <cs50.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>

void rotate(string str, int key);
bool only_digits(string s);

int main(int argc, string argv[])
{
    if (argc != 2)
    {
        printf("Usage: ./caesar key\n");
        return 1;
    }

    if (!only_digits(argv[1]))
    {
        printf("Usage: ./caesar key\n");
        return 1;
    }

    int key = atoi(argv[1]);

    string str = get_string("plaintext:");

    key %= 26;
    rotate(str, key);
    printf("ciphertext: %s\n", str);

    return 0;
}
bool only_digits(string s)
{
    for (int i = 0; s[i] != '\0'; i++)
    {
        if (s[i] < '0' || s[i] > '9')
        {
            return false;
        }
    }
    return true;
}

void rotate(string str, int key)
{
    for (int i = 0; str[i] != '\0'; i++)
    {
        if (str[i] >= 'a' && str[i] <= 'z')
        {
            int idx = str[i] - 'a';
            idx = (idx + key) % 26;
            str[i] = 'a' + idx;
        }
        else if (str[i] >= 'A' && str[i] <= 'Z')
        {
            int idx = str[i] - 'A';
            idx = (idx + key) % 26;
            str[i] = 'A' + idx;
        }
    }
}
```

=== `substitution/substitution.c`

```c
#include <stdio.h>
#include <cs50.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

bool only_digits(string s);
bool only_once(string s);
void map(string s, string key);

int main(int argc, string argv[]){
    if(argc != 2){
        printf("Usage: ./substitution key\n");
        return 1;
    }

    if(!only_digits(argv[1])){
        printf("Usage: ./substitution key\n");
        return 1;
    }


    if(strlen(argv[1]) != 26){
        printf("Usage: ./substitution key\n");
        return 1;
    }

    if(!only_once(argv[1])){
        printf("Usage: ./substitution key\n");
        return 1;
    }

    string key = argv[1];

    string str = get_string("plaintext:");
    map(str, key);

    printf("ciphertext: %s\n", str);

    return 0;
}

bool only_digits(string s){
    for(int i = 0; s[i] != '\0'; i ++){
        if(!((s[i] >= 'a' && s[i] <= 'z') || (s[i] >= 'A' && s[i] <= 'Z'))){
            return false;
        }
    }
    return true;
}


bool only_once(string s){
    int digits[26] = {0};
    for(int i = 0; s[i] != '\0'; i ++){
        if(s[i] >= 'a' && s[i] <= 'z'){
            int idx = s[i] - 'a';
            if(digits[idx] != 0){
                return false;
            }
            digits[idx] = 1;
        }else{
            int idx = s[i] - 'A';
            if(digits[idx] != 0){
                return false;
            }
            digits[idx] = 1;
        }
    }
    return true;
}

void map(string s, string key){
    for(int i = 0; s[i] != '\0'; i ++){
        int idx = 0;
        if(s[i] >= 'a' && s[i] <= 'z'){
            idx = s[i] - 'a';
            s[i] = tolower(key[idx]);
        }else if(s[i] >= 'A' && s[i] <= 'Z'){
            idx = s[i] - 'A';
            s[i] = toupper(key[idx]);
        }
    }
}
```

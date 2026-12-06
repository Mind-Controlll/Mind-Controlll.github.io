#import "../../../index.typ": template, tufted
#show: template.with(
  title: "CS50x Week 5 · Data Structures",
  description: "抽象数据类型（栈与队列）、动态数组与链表、二叉树、哈希表、字典树（Trie）与 Problem Set 5 题解。",
  date: datetime(year: 2026, month: 7, day: 30),
  category: "CS Courses",
  tags: ("CS50x",),
)

= Data Structures

== Abstract Data Types: Queues and Stacks

Data structures organize bytes in memory so that insertion, lookup, and deletion match the access pattern of a problem. Two foundational *abstract data types* (ADTs) specify behavior independently of underlying storage:

- *Queue* (FIFO — First In, First Out): elements enter at the back (`enqueue`) and leave from the front (`dequeue`).
- *Stack* (LIFO — Last In, First Out): elements are added (`push`) and removed (`pop`) from the same top end.

== Resizing Arrays vs. Linked Lists

#html.div(class: "marginnote margin-figure")[
  #image("linked_list.png", width: 100%, alt: "Linked list nodes scattered in heap memory connected by next pointers")
  #par[A linked list connects non-contiguous heap nodes via `next` pointers ending in `NULL`.]
]

A contiguous array gives $O(1)$ random access, but growing an array beyond its allocated capacity requires allocating a larger block (for example via `realloc`) and copying all $n$ existing elements in $O(n)$ time.

A *linked list* trades contiguous layout for dynamic growth by storing each value inside a `node` struct paired with a pointer to the next node:

```c
typedef struct node
{
    int number;
    struct node *next;
} node;
```

- Prepending a new node at the head takes $O(1)$ time without moving existing elements.
- Because nodes can live anywhere on the heap, indexing and searching require following `next` pointers sequentially in $O(n)$ time—without $O(1)$ random access to reach the midpoint, binary search loses its $O(log n)$ efficiency.
- Every node allocated with `malloc` must eventually be freed; save `node *next = ptr->next;` before calling `free(ptr)` (or free recursively in post-order).

== Trees and Binary Search Trees

#html.div(class: "marginnote margin-figure")[
  #image("binary_search_tree.png", width: 100%, alt: "Balanced binary search tree holding keys 1 through 7")
  #par[A balanced binary search tree preserves $O(log n)$ search by partitioning keys around each node.]
]

A *binary search tree* (BST) gives each node two child pointers (`left` and `right`) maintaining the invariant that every key in the left subtree is smaller than the node and every key in the right subtree is larger:

```c
typedef struct node
{
    int number;
    struct node *left;
    struct node *right;
} node;
```

- When the tree stays balanced, search and insertion take $O(log n)$ time via recursive divide-and-conquer.
- Without balancing, inserting already-sorted keys degenerates the tree into a $O(n)$ linked list.

== Hash Tables and Tries

#html.div(class: "marginnote margin-figure")[
  #image("hash_table.png", width: 100%, alt: "Hash table with 26 letter buckets and separate chaining linked lists")
  #par[Hash table: an array of buckets paired with linked-list chains for collision resolution.]
]

- *Hash Table*: combines an array of $N$ buckets with linked lists (*separate chaining*) to resolve collisions. A *hash function* maps a key (such as a word) into bucket index `0 .. N - 1`. With a well-distributed hash function and sufficient buckets, average lookup approaches $O(1)$, though worst-case degrades to $O(n)$ if all keys collide into one bucket.

#html.div(class: "marginnote margin-figure")[
  #image("trie.png", width: 100%, alt: "Trie structure spelling a word character by character across pointer arrays")
  #par[Trie: each level branches on a character for $O(k)$ lookup independent of dictionary size.]
]

- *Trie* (retrieval tree): a tree where each node holds an array of child pointers indexed by character (e.g., 26 letters). Lookup time depends only on word length $k$, giving $O(1)$ with respect to dictionary size $n$, at the expense of significantly higher memory usage per node.

#table(
  columns: 4,
  table.header([Structure], [Search (Avg / Worst)], [Insert (Typical)], [Memory Overhead]),
  [Sorted Array], [$O(log n)$ / $O(log n)$], [$O(n)$], [Low (contiguous)],
  [Linked List], [$O(n)$ / $O(n)$], [$O(1)$ at head], [1 pointer / node],
  [Balanced BST], [$O(log n)$ / $O(log n)$], [$O(log n)$], [2 pointers / node],
  [Hash Table], [$O(1)$ / $O(n)$], [$O(1)$], [Bucket array + pointers],
  [Trie], [$O(k)$ / $O(k)$], [$O(k)$], [High (pointer array / node)],
)

== Problem set

=== `inheritance/inheritance.c`

```c
// Simulate genetic inheritance of blood type
#define _DEFAULT_SOURCE
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

// Each person has two parents and two alleles
typedef struct person
{
    struct person *parents[2];
    char alleles[2];
} person;

const int GENERATIONS = 3;
const int INDENT_LENGTH = 4;

person *create_family(int generations);
void print_family(person *p, int generation);
void free_family(person *p);
char random_allele();

int main(void)
{
    // Seed random number generator
    srandom(time(0));

    // Create a new family with three generations
    person *p = create_family(GENERATIONS);

    // Print family tree of blood types
    print_family(p, 0);

    // Free memory
    free_family(p);
}

// Create a new individual with `generations`
person *create_family(int generations)
{
    // TODO: Allocate memory for new person
    person* new_person = (person*)malloc(sizeof(person));
    if(new_person == NULL){
        printf("Failed to create new person!\n");
        return NULL;
    }
    char gene[3] = {'A', 'B', 'O'};

    // If there are still generations left to create
    if (generations > 1)
    {
        // Create two new parents for current person by recursively calling create_family
        person *parent0 = create_family(generations - 1);
        person *parent1 = create_family(generations - 1);

        // TODO: Set parent pointers for current person
        new_person->parents[0] = parent0;
        new_person->parents[1] = parent1;

        // TODO: Randomly assign current person's alleles based on the alleles of their parents
        new_person->alleles[0] = parent0->alleles[random() % 2];
        new_person->alleles[1] = parent1->alleles[random() % 2];
    }

    // If there are no generations left to create
    else
    {
        // TODO: Set parent pointers to NULL
        new_person->parents[0] = NULL;
        new_person->parents[1] = NULL;

        // TODO: Randomly assign alleles
        new_person->alleles[0] = gene[random() % 3];
        new_person->alleles[1] = gene[random() % 3];
    }

    // TODO: Return newly created person
    return new_person;
}

// Free `p` and all ancestors of `p`.
void free_family(person *p)
{
    // TODO: Handle base case
    if(p == NULL){
        return;
    }

    // TODO: Free parents recursively

    free_family(p->parents[0]);
    free_family(p->parents[1]);


    // TODO: Free child
    free(p);
}

// Print each family member and their alleles.
void print_family(person *p, int generation)
{
    // Handle base case
    if (p == NULL)
    {
        return;
    }

    // Print indentation
    for (int i = 0; i < generation * INDENT_LENGTH; i++)
    {
        printf(" ");
    }

    // Print person
    if (generation == 0)
    {
        printf("Child (Generation %i): blood type %c%c\n", generation, p->alleles[0], p->alleles[1]);
    }
    else if (generation == 1)
    {
        printf("Parent (Generation %i): blood type %c%c\n", generation, p->alleles[0], p->alleles[1]);
    }
    else
    {
        for (int i = 0; i < generation - 2; i++)
        {
            printf("Great-");
        }
        printf("Grandparent (Generation %i): blood type %c%c\n", generation, p->alleles[0], p->alleles[1]);
    }

    // Print parents of current generation
    print_family(p->parents[0], generation + 1);
    print_family(p->parents[1], generation + 1);
}

// Randomly chooses a blood type allele.
char random_allele()
{
    int r = random() % 3;
    if (r == 0)
    {
        return 'A';
    }
    else if (r == 1)
    {
        return 'B';
    }
    else
    {
        return 'O';
    }
}
```

=== `speller/dictionary.h`

```c
// Declares a dictionary's functionality

#ifndef DICTIONARY_H
#define DICTIONARY_H

#include <stdbool.h>

// Maximum length for a word
// (e.g., pneumonoultramicroscopicsilicovolcanoconiosis)
#define LENGTH 45

// Prototypes
bool check(const char *word);
unsigned int hash(const char *word);
bool load(const char *dictionary);
unsigned int size(void);
bool unload(void);

#endif // DICTIONARY_H
```

=== `speller/dictionary.c`

```c
// Implements a dictionary's functionality

#include <ctype.h>
#include <stdbool.h>
#include <string.h>
#include <stdio.h>
#include <stdlib.h>
#include <strings.h>

#include "dictionary.h"

// Represents a node in a hash table
typedef struct node
{
    char word[LENGTH + 1];
    struct node *next;
} node;

// TODO: Choose number of buckets in hash table
const unsigned int N = 26;

// Hash table
node *table[N];

// Returns true if word is in dictionary, else false
bool check(const char *word)
{
    // TODO
    int idx = hash(word);
    node* cur = table[idx];
    while(cur != NULL){
        if(strcasecmp(cur->word, word) == 0){
            return true;
        }
        cur = cur->next;
    }
    return false;
}

// Hashes word to a number
unsigned int hash(const char *word)
{
    // TODO: Improve this hash function
    int idx = 0;
    for(int i = 0; word[i] != '\0'; i ++){
        int num = 0;
        if(word[i] >= 'A' && word[i] <= 'Z'){
            num = word[i] - 'A';
        }else if(word[i] >= 'a' && word[i] <= 'z'){
            num = word[i] -'a';
        }else{
            num = abs(word[i]);
        }
        idx =( idx * i + num) % N;
    }
    return idx;
}

// Loads dictionary into memory, returning true if successful, else false
unsigned int count = 0;
bool load(const char *dictionary)
{
    // TODO
    // Open the dictionary file
    FILE* source = fopen(dictionary, "r");
    if(source == NULL){
        printf("Failed to load dictionary!\n");
        return false;
    }
    char word[LENGTH +1];

    // Read each word in the file
    while(fscanf(source, "%45s", word) == 1){
        node* new_node = (node*)malloc(sizeof(node));
        if(new_node == NULL){
            fclose(source);
            return false;
        }
        count ++;
        strcpy(new_node->word, word);
        unsigned int idx = hash(word);

        // Add each word to the hash table
        new_node->next = table[idx];
        table[idx] = new_node;
    }


    // Close the dictionary file
    fclose(source);
    return true;
}

// Returns number of words in dictionary if loaded, else 0 if not yet loaded
unsigned int size(void)
{
    // TODO
    return count;
}

// Unloads dictionary from memory, returning true if successful, else false
bool free_words(node* node){
    if(node == NULL){
        return true;
    }
    free_words(node->next);
    free(node);
    count --;
    return true;
}
bool unload(void)
{
    // TODO
    for(int i = 0; i < N; i ++){
        if(free_words(table[i])){
            table[i] = NULL;
            continue;
        }
    }
    return true;
}
```

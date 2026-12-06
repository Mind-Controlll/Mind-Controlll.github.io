#import "../../../index.typ": template, tufted
#show: template.with(
  title: "CS50x Week 3 · Algorithms",
  description: "搜索算法、渐近复杂度（Big O / Omega / Theta）、自定义结构体、排序与递归，以及 Problem Set 3 题解。",
  date: datetime(year: 2026, month: 7, day: 26),
  category: "CS Courses",
  tags: ("CS50x",),
)

= Algorithms

== Searching

#html.div(class: "marginnote margin-figure")[
  #image("searching_blackbox.png", width: 100%, alt: "Searching an array of lockers returning a boolean result")
  #par[Searching abstracts an array lookup into a `bool` decision.]
]

Given an array of $n$ elements, we want to determine whether a target value exists in it. Two canonical strategies illustrate the trade-off between data prerequisites and running time:

- *Linear Search*: inspect elements one by one from left to right. It works on any unsorted array, taking $O(n)$ in the worst case and $Omega(1)$ if the target happens to sit at index `0`.
- *Binary Search*: require the array to be sorted first, then compare against the midpoint and discard half of the remaining search space on every step. This reduces worst-case running time to $O(log n)$, while best-case remains $Omega(1)$.

== Running Time and Asymptotic Notation

#html.div(class: "marginnote margin-figure")[
  #image("running_time_curves.png", width: 100%, alt: "Growth rate comparison between O(n) and O(log n)")
  #par[Asymptotic growth comparison: $O(n)$ linear scan vs. $O(log n)$ binary search.]
]

Rather than measuring exact wall-clock seconds—which depend on hardware and constant factors—we characterize how a chosen running-time function scales as input size $n$ grows:

- *Big $O$*: asymptotic upper bound on a running-time function (in CS50, commonly applied to worst-case time).
- *Big $Omega$*: asymptotic lower bound on a running-time function (commonly applied to best-case time, though upper and lower bounds can be stated for either case).
- *Big $Theta$*: tight asymptotic bound when a function's upper ($O$) and lower ($Omega$) bounds share the same order of growth.

Common complexity classes ordered from fastest to slowest growth:

```text
O(1) < O(log n) < O(n) < O(n log n) < O(n^2)
```

== Structs

Parallel arrays (for instance, separate `names[]` and `numbers[]` arrays) are fragile because reordering one array can easily desynchronize the other. C lets us bundle related fields into a single user-defined type with `typedef struct`:

```c
#include <cs50.h>
#include <stdio.h>
#include <string.h>

typedef struct
{
    string name;
    string number;
} person;

int main(void)
{
    person people[2];
    people[0].name = "Carter";
    people[0].number = "+1-617-495-1000";
    people[1].name = "David";
    people[1].number = "+1-949-468-2750";

    string target = get_string("Name: ");
    for (int i = 0; i < 2; i++)
    {
        if (strcmp(people[i].name, target) == 0)
        {
            printf("Found %s\n", people[i].number);
            return 0;
        }
    }
    printf("Not found\n");
    return 1;
}
```

Remember that comparing strings in C uses `strcmp(a, b) == 0` from `<string.h>` rather than `a == b`.

== Sorting

#html.div(class: "marginnote margin-figure")[
  #image("sorting_lockers.png", width: 100%, alt: "Indexed array of elements from 0 to n - 1 ready to be sorted")
  #par[Sorting reorders an indexed array `0 .. n - 1` to unlock $O(log n)$ lookup.]
]

Sorting turns unstructured data into ordered data so fast queries such as binary search become possible. Week 3 contrasts three foundational sorting algorithms:

- *Selection Sort*: on each pass `i`, scan the unsorted suffix to find the smallest remaining element and swap it into position `i`. It performs $(n - 1) + (n - 2) + dots.c + 1 = n(n - 1)/2$ comparisons regardless of initial order, giving $Theta(n^2)$.
- *Bubble Sort*: repeatedly compare adjacent pairs and swap any out-of-order elements, bubbling larger elements toward the end. Worst-case is $O(n^2)$, but an early-exit check (stopping when a full pass makes zero swaps) yields $Omega(n)$ on already-sorted input.
- *Merge Sort*: recursively split the array into halves until subarrays have size 1, then merge sorted halves in linear time. Dividing takes $log_2 n$ levels with $O(n)$ work per level, achieving $Theta(n log n)$ at the cost of $O(n)$ auxiliary memory.

#table(
  columns: 4,
  table.header([Algorithm], [Worst Case], [Best Case], [Extra Space]),
  [Selection Sort], [$Theta(n^2)$], [$Theta(n^2)$], [$O(1)$],
  [Bubble Sort], [$O(n^2)$], [$Omega(n)$], [$O(1)$],
  [Merge Sort], [$Theta(n log n)$], [$Theta(n log n)$], [$O(n)$],
)

== Recursion

A *recursive* function solves a problem by reducing it to smaller instances of itself until reaching a *base case* that terminates the recursion:

```c
#include <stdio.h>

void draw(int n)
{
    if (n <= 0)
    {
        return;
    }

    draw(n - 1);

    for (int i = 0; i < n; i++)
    {
        printf("#");
    }
    printf("\n");
}
```

Recursion is not only the backbone of Merge Sort; it also gives a natural way to detect cycles in directed graphs (such as checking reachability in Tideman's `lock_pairs`).

== Problem set

=== `sort/answers.txt`

_Note: preserved verbatim from the original submission; in the explanation text below, the rationales for `sort1` (Bubble Sort, $Omega(n)$ on sorted input) and `sort3` (Selection Sort, $Theta(n^2)$ across all inputs) were swapped relative to their headers._

```text
sort1 uses: Bubble sort

How do you know?:  It took approximately the same amount of time
to sort already sorted, reversed, and random inputs. Selection
sort must scan the remaining unsorted portion of the array on
every pass, even when the input is already sorted. Therefore, its
running time is Theta(n^2) in all cases.

sort2 uses: Merge sort

How do you know?: quicker than other two sort algorithms in ramdom queue

sort3 uses: Selection sort

How do you know?: It was much faster on already sorted input than
on random or reversed input. Bubble sort can stop after one pass
if no swaps are made, so its best-case running time is Omega(n).
However, random and reversed inputs require many comparisons and
swaps, resulting in O(n^2) running time.
```

=== `plurality/plurality.c`

```c
#include <cs50.h>
#include <stdio.h>
#include <string.h>

// Max number of candidates
#define MAX 9

// Candidates have name and vote count
typedef struct
{
    string name;
    int votes;
} candidate;

// Array of candidates
candidate candidates[MAX];

// Number of candidates
int candidate_count;

// Function prototypes
bool vote(string name);
void print_winner(void);

int main(int argc, string argv[])
{
    // Check for invalid usage
    if (argc < 2)
    {
        printf("Usage: plurality [candidate ...]\n");
        return 1;
    }

    // Populate array of candidates
    candidate_count = argc - 1;
    if (candidate_count > MAX)
    {
        printf("Maximum number of candidates is %i\n", MAX);
        return 2;
    }
    for (int i = 0; i < candidate_count; i++)
    {
        candidates[i].name = argv[i + 1];
        candidates[i].votes = 0;
    }

    int voter_count = get_int("Number of voters: ");

    // Loop over all voters
    for (int i = 0; i < voter_count; i++)
    {
        string name = get_string("Vote: ");

        // Check for invalid vote
        if (!vote(name))
        {
            printf("Invalid vote.\n");
        }
    }

    // Display winner of election
    print_winner();
}

// Update vote totals given a new vote
bool vote(string name)
{
    // TODO
    for(int i = 0; i != candidate_count; i ++){
        if(strcmp(candidates[i].name ,name) == 0){
            candidates[i].votes ++;
            return true;
        }
    }
    return false;
}

// Print the winner (or winners) of the election
void print_winner(void)
{
    // TODO
    int max_votes = 0;
    for(int i = 0;  i != candidate_count; i ++){
        if(candidates[i].votes > max_votes){
            max_votes = candidates[i].votes;
        }
    }
    for (int i = 0; i < candidate_count; i++)
{
    if (candidates[i].votes == max_votes)
    {
        printf("%s\n", candidates[i].name);
    }
}
    return;
}
```

=== `runoff/runoff.c`

```c
#include <cs50.h>
#include <stdio.h>
#include <string.h>

// Max voters and candidates
#define MAX_VOTERS 100
#define MAX_CANDIDATES 9

// preferences[i][j] is jth preference for voter i
int preferences[MAX_VOTERS][MAX_CANDIDATES];

// Candidates have name, vote count, eliminated status
typedef struct
{
    string name;
    int votes;
    bool eliminated;
} candidate;

// Array of candidates
candidate candidates[MAX_CANDIDATES];

// Numbers of voters and candidates
int voter_count;
int candidate_count;

// Function prototypes
bool vote(int voter, int rank, string name);
void tabulate(void);
bool print_winner(void);
int find_min(void);
bool is_tie(int min);
void eliminate(int min);

int main(int argc, string argv[])
{
    // Check for invalid usage
    if (argc < 2)
    {
        printf("Usage: runoff [candidate ...]\n");
        return 1;
    }

    // Populate array of candidates
    candidate_count = argc - 1;
    if (candidate_count > MAX_CANDIDATES)
    {
        printf("Maximum number of candidates is %i\n", MAX_CANDIDATES);
        return 2;
    }
    for (int i = 0; i < candidate_count; i++)
    {
        candidates[i].name = argv[i + 1];
        candidates[i].votes = 0;
        candidates[i].eliminated = false;
    }

    voter_count = get_int("Number of voters: ");
    if (voter_count > MAX_VOTERS)
    {
        printf("Maximum number of voters is %i\n", MAX_VOTERS);
        return 3;
    }

    // Keep querying for votes
    for (int i = 0; i < voter_count; i++)
    {

        // Query for each rank
        for (int j = 0; j < candidate_count; j++)
        {
            string name = get_string("Rank %i: ", j + 1);

            // Record vote, unless it's invalid
            if (!vote(i, j, name))
            {
                printf("Invalid vote.\n");
                return 4;
            }
        }

        printf("\n");
    }

    // Keep holding runoffs until winner exists
    while (true)
    {
        // Calculate votes given remaining candidates
        tabulate();

        // Check if election has been won
        bool won = print_winner();
        if (won)
        {
            break;
        }

        // Eliminate last-place candidates
        int min = find_min();
        bool tie = is_tie(min);

        // If tie, everyone wins
        if (tie)
        {
            for (int i = 0; i < candidate_count; i++)
            {
                if (!candidates[i].eliminated)
                {
                    printf("%s\n", candidates[i].name);
                }
            }
            break;
        }

        // Eliminate anyone with minimum number of votes
        eliminate(min);

        // Reset vote counts back to zero
        for (int i = 0; i < candidate_count; i++)
        {
            candidates[i].votes = 0;
        }
    }
    return 0;
}

// Record preference if vote is valid
bool vote(int voter, int rank, string name)
{
    // TODO
    for(int i = 0; i < candidate_count; i ++){
        if(strcmp(name, candidates[i].name) == 0){
            preferences[voter][rank] = i;
            return true;
        }
    }
    return false;
}

// Tabulate votes for non-eliminated candidates
void tabulate(void)
{
    // TODO
    for(int i = 0; i < voter_count; i ++){
        for(int j = 0; j < candidate_count; j ++){
            if(candidates[preferences[i][j]].eliminated == false){
                candidates[preferences[i][j]].votes ++;
                break;
            }
        }
    }
    return;
}

// Print the winner of the election, if there is one
bool print_winner(void)
{
    // TODO
    for(int i = 0; i < candidate_count; i ++){
        if(candidates[i].votes > voter_count/2){
            printf("%s\n",candidates[i].name);
            return true;
        }
    }
    return false;
}

// Return the minimum number of votes any remaining candidate has
int find_min(void)
{
    // TODO
    int minum = voter_count +1;
    for(int i = 0; i < candidate_count; i ++){
        if(candidates[i].votes < minum && candidates[i].eliminated == false){
            minum = candidates[i].votes;
        }
    }
    return minum;
}

// Return true if the election is tied between all candidates, false otherwise
bool is_tie(int min)
{
    // TODO
    for(int i = 0; i < candidate_count; i ++){
        if(candidates[i].votes != min && candidates[i].eliminated == false){
            return false;
        }
    }
    return true;
}

// Eliminate the candidate (or candidates) in last place
void eliminate(int min)
{
    // TODO
    for(int i = 0; i < candidate_count; i ++){
        if(candidates[i].votes == min && candidates[i].eliminated == false){
            candidates[i].eliminated = true;
        }
    }
    return;
}
```

=== `tideman/tideman.c`

```c
#include <cs50.h>
#include <stdio.h>
#include <string.h>

// Max voters and candidates
#define MAX_VOTERS 100
#define MAX_CANDIDATES 9

// preferences[i][j] is number of voters who prefer candidate i over candidate j
int preferences[MAX_CANDIDATES][MAX_CANDIDATES];

//locked[i][j] represents if the existence of an edge pointing from candidate `i` to candidate `j`
bool locked[MAX_CANDIDATES][MAX_CANDIDATES];

typedef struct{
    int winner;
    int loser;
} pair;

string candidates[MAX_CANDIDATES];

pair pairs[MAX_CANDIDATES * (MAX_CANDIDATES - 1) / 2];

int pair_count = 0;
int candidate_count;

bool vote(int rank, string name, int ranks[]);
void record_preferences(int ranks[]);
void add_pairs(void);
void sort_pairs(void);
void lock_pairs(void);
void print_winner(void);
bool has_path(int start, int target);

int main(int argc, string argv[]){
    if(argc < 2){
        printf("Usage: tideman [candidate ...]\n");
        return 1;
    }

    candidate_count = argc - 1;
    if (candidate_count > MAX_CANDIDATES)
    {
        printf("Maximum number of candidates is %i\n", MAX_CANDIDATES);
        return 2;
    }

    for(int i = 0;  i != candidate_count; i ++){
        candidates[i] = argv[i +1];
    }


    //  initial graph will have no edges in it.
    for(int i = 0; i < candidate_count; i ++){
        for(int j = 0; j < candidate_count; j ++){
            locked[i][j] = false;
        }
    }

    int voter_count = get_int("Number of voters: ");
    if (voter_count > MAX_VOTERS)
    {
        printf("Maximum number of voters is %i\n", MAX_VOTERS);
        return 3;
    }

    int ranks[candidate_count];
    for(int i = 0; i < voter_count; i ++){
        for(int j = 0; j < candidate_count; j ++){
            string name = get_string("Rank %i: ", j + 1);
            if(!vote(j, name, ranks)){
                printf("invalid vote\n");
                return 4;
            };
        }
        record_preferences(ranks);
    }

    add_pairs();
    sort_pairs();
    lock_pairs();
    print_winner();

    return 0;
}

bool vote(int j, string name, int ranks[]){
    for(int idx = 0; idx != candidate_count; idx ++){
        if(strcmp(candidates[idx], name) == 0){
            ranks[j] = idx;
            return true;
        }
    }
    return false;
}

void record_preferences(int ranks[]){
    for(int i = 0; i != candidate_count; i ++){
        for(int j = i +1; j != candidate_count; j ++){
            preferences[ranks[i]][ranks[j]] ++;
        }
    }
}

void add_pairs(){
    for(int i = 0; i < candidate_count; i ++){
        for(int j = i +1; j < candidate_count; j ++){
            if(preferences[i][j] > preferences[j][i]){
                pair p;
                p.winner = i;
                p.loser = j;
                pairs[pair_count] = p;
                pair_count ++;
            }else if(preferences[i][j] < preferences[j][i]){
                pair p;
                p.winner = j;
                p.loser = i;
                pairs[pair_count] = p;
                pair_count ++;
            }else{
                continue;
            }
        }
    }
}

void sort_pairs(void)
{
    for (int i = 0; i < pair_count - 1; i++)
    {
        for (int j = i + 1; j < pair_count; j++)
        {
            int strength_i =
                preferences[pairs[i].winner][pairs[i].loser];

            int strength_j =
                preferences[pairs[j].winner][pairs[j].loser];

            if (strength_j > strength_i)
            {
                pair temporary = pairs[i];
                pairs[i] = pairs[j];
                pairs[j] = temporary;
            }
        }
    }
}

bool has_path(int start, int target)
{
    // 已经到达目标
    if (start == target)
    {
        return true;
    }

    // 检查 start 指向的所有候选人
    for (int i = 0; i < candidate_count; i++)
    {
        if (locked[start][i])
        {
            if (has_path(i, target))
            {
                return true;
            }
        }
    }

    return false;
}

void lock_pairs(void)
{
    for (int i = 0; i < pair_count; i++)
    {
        int winner = pairs[i].winner;
        int loser = pairs[i].loser;

        // 如果 loser 无法回到 winner，加入这条边不会形成环
        if (!has_path(loser, winner))
        {
            locked[winner][loser] = true;
        }
    }
}

void print_winner(){
   for(int i = 0 ; i != candidate_count; i ++){
    bool has_incoming_edge = false;
    for(int j = 0; j != candidate_count; j ++){
        if(locked[j][i] == true){
            has_incoming_edge = true;
            break;
        }
    }
    if(!has_incoming_edge){
        printf("%s\n", candidates[i]);
        return;
    }
   }
}
```

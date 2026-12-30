#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define SQUARE(X) ((X) * (X))
#define JOIN(A, B) A ## B

typedef struct node_s node_t;
struct node_s
{
	int value;
	char tag;
	node_t *next;
	union { int i; char c[4]; } u;
};

typedef int (*operation_t)(int, int);

enum { RED, GREEN = 5, BLUE };

static int counter;
int one = 1;
int table[5] = { 1, 1, 2, 3, 5 };
char *names[] = { "zero", "one", "two" };

int add(int a, int b) { return a + b; }
int sub(int a, int b) { return a - b; }
int apply(operation_t op, int a, int b) { return op(a, b); }
int count(void) { counter++; return 1; }
int fib(int n) { return n < 2 ? n : fib(n - 1) + fib(n - 2); }

int classify(int c)
{
	switch (c)
	{
		case 1:
		case 2:
			return 10;
		case RED:
			c = 7;
			break;
		case 'x':
			c = 3;
			break;
		default:
			return -1;
	}
	return c;
}

int main(int argc, char *argv[])
{
	node_t *list = NULL;
	for (int i = 0; i < 4; i++)
	{
		node_t *node = (node_t*)malloc(sizeof(node_t));
		node->value = SQUARE(i + 1);
		node->tag = 'a' + i;
		node->u.i = i;
		node->next = list;
		list = node;
	}
	for (node_t *n = list; n != NULL; n = n->next)
		printf("%d %c %d\n", n->value, n->tag, n->u.c[0]);

	if (0 && count())
		printf("wrong\n");
	if (1 || count())
		printf("%d\n", counter);
	if (list != NULL && list->next && count())
		printf("%d\n", counter);

	printf("%d %d %d\n", classify(1), classify('x'), classify(99));
	printf("%d %d\n", classify(RED), GREEN + BLUE);
	printf("%d %d\n", apply(add, 4, 9), apply(sub, 4, 9));
	printf("%d\n", fib(15));
	printf("%s %s %d\n", names[2], names[JOIN(on, e)], table[4]);

	int i = 0;
	do
	{
		i++;
		if (i == 2)
			continue;
		if (i == 5)
			goto done;
		printf("%d ", i);
	}
	while (i < 10);
done:
	printf("done %d\n", i);

	int m[3][4];
	for (int r = 0; r < 3; r++)
		for (int c = 0; c < 4; c++)
			m[r][c] = r * 10 + c;
	printf("%d %d\n", m[2][3], m[1][0]);

	char buffer[50];
	strcpy(buffer, "hello");
	strcat(buffer, " world");
	char *p = strchr(buffer, 'w');
	printf("%s %d %d %d\n", p, (int)(p - buffer), (int)strlen(buffer), strcmp("a", "b") < 0);
	*p = 'W';
	printf("%s %c\n", buffer, *(p + 1));

	return 3;
}

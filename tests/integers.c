#include <stdio.h>

int ident(int x) { return x; }

int main(int argc, char *argv[])
{
	int a = -7;
	int b = 2;
	unsigned int u = 0xFFFFFFF0;
	unsigned char uc = 250;
	char sc = -3;
	unsigned short us = 65535;
	printf("%d %d %d %d %d\n", a + b, a - b, a * b, a / b, a % b);
	printf("%u %u %u\n", u / 7, u % 7, u >> 4);
	printf("%d %d\n", a >> 1, 1 << 30);
	printf("%d %d\n", sc >> 1, uc >> 1);
	int sh = -1000;
	sh >>= 3;
	printf("%d %d\n", sh, (a >> 1) + 10);
	printf("%d %d %d\n", a & 12, a | 12, a ^ 12);
	printf("%d %d %d %d\n", ~a, !a, -a, !0);
	printf("%d %d\n", a < b, u < 5);
	uc += 10;
	us++;
	sc -= 126;
	printf("%d %d %d\n", uc, us, sc);
	int big = 2147483647;
	unsigned int wrap = 4294967295;
	wrap += 2;
	printf("%u %d\n", wrap, big - 1);
	printf("%d\n", ident(0x7FFFFFFF) - 0x7FFFFFFE);
	int i = 5;
	int j = i++ + 1;
	int k = --i * 2;
	printf("%d %d %d\n", i, j, k);
	i = j = 9;
	i <<= 3;
	i ^= 1;
	i /= 3;
	i %= 10;
	printf("%d %d %d\n", i, j, i > 3 ? 1 : 2);
	printf("%d %d %d\n", (int)sizeof(char), (int)sizeof(int), (int)sizeof(char *));
	printf("%d %d %d %d %d\n", 'a', '\n', '\x41', '\'', '\\');
	printf("%d %d %d %d\n", '\0', '\1', '\7', '\101');
	printf("%x %5d|%s\n", 48879, 42, "end");
	return 0;
}

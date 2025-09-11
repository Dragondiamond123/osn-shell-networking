CC = gcc
CFLAGS = -std=c99 -D_POSIX_C_SOURCE=200809L -D_XOPEN_SOURCE=700 -Wall -Wextra -Werror -Wno-unused-parameter -fno-asm
SRCDIR = src
INCDIR = include
OBJDIR = obj


SOURCES = $(wildcard $(SRCDIR)/*.c)
OBJECTS = $(SOURCES:$(SRCDIR)/%.c=$(OBJDIR)/%.o)
TARGET = shell.out


INCLUDES = -I$(INCDIR)

.PHONY: all clean

all: $(TARGET)

$(TARGET): $(OBJECTS) | $(OBJDIR)
	$(CC) $(OBJECTS) -o $@

$(OBJDIR)/%.o: $(SRCDIR)/%.c | $(OBJDIR)
	$(CC) $(CFLAGS) $(INCLUDES) -c $< -o $@

$(OBJDIR):
	mkdir -p $(OBJDIR)

clean:
	rm -rf $(OBJDIR) $(TARGET)


main: $(OBJDIR)/main.o
prompt: $(OBJDIR)/prompt.o
parser: $(OBJDIR)/parser.o
builtins: $(OBJDIR)/builtins.o
executor: $(OBJDIR)/executor.o
history: $(OBJDIR)/history.o
signals: $(OBJDIR)/signals.o
jobs: $(OBJDIR)/jobs.o
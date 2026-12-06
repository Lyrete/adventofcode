.PHONY: run iex mix create-new

DAY ?= 1
FN  ?= out
FILE = lib/days/$(DAY).ex
UTILS = $(wildcard lib/utils/*.ex)
REQS = $(foreach f,$(UTILS) $(FILE),Code.require_file("$(f)");)

# Run one day without compiling the project
run:
	elixir -e '$(REQS) Day$(DAY).$(FN)()'

# Interactive shell with only that day (and utils) loaded
iex:
	iex $(UTILS) $(FILE)

# Run through Mix (incremental compile of the whole project)
mix:
	mix run -e 'Day$(DAY).$(FN)()'

create-new:
	./scripts/make_day.sh

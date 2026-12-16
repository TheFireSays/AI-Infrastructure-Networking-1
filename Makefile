# Short commands for the lab. Run them from the repo's top folder.
#   make up      build the fabric, fully configured
#   make blank   build the fabric with the switches unconfigured (lab 01)
#   make check   check BGP and ping between the GPU hosts
#   make pingmesh  ping every GPU host from every other one, as a table
#   make down    remove the fabric
#   make reset   remove it and build it again from the config files
#   make save    save every switch's configuration to saved/
#   make restore rebuild the fabric from saved/ (after a stop or make down)
#
# Traffic and troubleshooting (Course 1, modules 1 to 12):
#   make links SPEED=200M            set link speeds (also LOSS=, DELAY=, QUEUE=, LINK=)
#   make traffic PATTERN=ring SIZE=50M   send a GPU-style traffic pattern, print a flow log
#   make allreduce SIZE=200M         run a ring all-reduce across the four hosts
#   make counters / counters-clear   one table of every switch port's counters
#   make break                       break something and get a trouble ticket
#   make grade                       check the fabric is healthy (STRICT=1 for the capstone)

TOPO := fabric/fabric.clab.yml

up:
	echo full > fabric/configs/lab-mode
	bash scripts/get-sonic.sh
	sudo containerlab deploy -t $(TOPO) --reconfigure

blank:
	echo blank > fabric/configs/lab-mode
	bash scripts/get-sonic.sh
	sudo containerlab deploy -t $(TOPO) --reconfigure

check:
	bash scripts/fabric-check.sh

pingmesh:
	@COUNT="$(COUNT)" bash scripts/pingmesh.sh

down:
	sudo containerlab destroy -t $(TOPO) --cleanup

reset: down up

save:
	@bash scripts/save.sh

restore:
	@bash scripts/restore.sh

reset-blank: down blank

links:
	@SPEED="$(SPEED)" LOSS="$(LOSS)" DELAY="$(DELAY)" QUEUE="$(QUEUE)" LINK="$(LINK)" bash scripts/links.sh

traffic:
	@PATTERN="$(PATTERN)" SIZE="$(SIZE)" FROM="$(FROM)" TO="$(TO)" bash scripts/traffic.sh

allreduce:
	@SIZE="$(SIZE)" RING="$(RING)" bash scripts/allreduce.sh

counters:
	@bash scripts/counters.sh

counters-clear:
	@bash scripts/counters.sh clear

break:
	@TICKET="$(TICKET)" bash scripts/break.sh

grade:
	@STRICT="$(STRICT)" bash scripts/grade.sh

.PHONY: up blank check pingmesh down reset reset-blank save restore links traffic allreduce counters counters-clear break grade

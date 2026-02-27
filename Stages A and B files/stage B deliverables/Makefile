# Define Coverage Flags:
# line+cond+fsm+tgl+branch = Code Coverage
# assert = Assertion Coverage
CM_FLAGS = -cm line+cond+fsm+tgl+branch+assert

all:	clean comp run waveverdi

test:   comp run

clean:
	\rm -rf simv* csrc* *.log *.fsdb *.rc *.key verdi_config_file verdiLog *.conf
	\rm -rf simv.vdb  # Clean the coverage database too

comp:
	# Added $(CM_FLAGS) to instrument the design
	vcs -f build.cud -sverilog -kdb +vcs+fsdbon $(CM_FLAGS)

run:
	# Added $(CM_FLAGS) to save coverage data during simulation
	qrsh -V -cwd -b y -q normal ./simv $(CM_FLAGS) 2>&1 | tee log
	#qrsh -V -cwd -b y -q sim_normal ./simv $(CM_FLAGS) +ntb_random_seed_automatic 2>&1 | tee log

waveverdi: 	
	verdi -ssf novas.fsdb

coverage:
	verdi -cov -covdir simv.vdb

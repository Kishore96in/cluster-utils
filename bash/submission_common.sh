#TODO: to make things shell-independent, may make sense to just package each function as an individual bash script (but need to figure out how to reuse code in that case).

#NOTE: must be sourced after either of schedulers/{pbs,slurm}/submission.sh

function sub {
	#Submit jobs given a set of directories as arguments
	cdir=$(pwd)
	for dir in "$@"
	do
		if test -e "$dir"; then
			(
			cd "$dir"
			
			#Load modules to ensure that SLURM picks up the right environment for the job
			if test -e "load_modules.sh"; then
				module purge
				source load_modules.sh
			fi
			
			$_submit_batch "$_job_script_name"
			if [ $? -ne 0 ]
			then
				echo "$(tput bold)"
				echo "Failed submitting job in $dir"
				echo "$(tput sgr0)"
			else
				echo "Successfully submitted job in $dir"
			fi
			)
		else
			echo $dir does not exist!
		fi
	done
}

function subh {
	local _submit_batch_orig="$_submit_batch"
	local _submit_batch="$_submit_batch_orig $_submit_batch_held_flag"
	sub "$@"
}

function sub_custom_script {
	# First argument is the name of the job script to submit; following arguments are directories
	local _job_script_name="$1"
	shift
	sub "$@"
}

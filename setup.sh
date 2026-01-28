#!/bin/bash

source /cvmfs/cms.cern.ch/cmsset_default.sh

# Check if we're inside the singularity container
if [ -z "$SINGULARITY_NAME" ] && [ ! -d "/.singularity.d" ]; then
  echo "============================================"
  echo "Starting singularity container..."
  echo "After entering, please source this script again:"
  echo "  source setup.sh"
  echo "============================================"
  cmssw-el8
  return 0 2>/dev/null || exit 0
fi

echo "Running setup inside container..."

if [ -r CMSSW_14_0_19/src ] ; then
  echo "CMSSW_14_0_19 already exists"
else
  cmsrel CMSSW_14_0_19
fi
cd CMSSW_14_0_19/src
cmsenv


if [ ! -d event-producer ] ; then
  echo "Cloning event-producer repository"
  git clone git@github.com:SWuchterl/event-producer.git
  cd event-producer
  git checkout run3
else
  echo "event-producer repository already exists"
  cd event-producer
fi

# only on DESY 
if [ -r /cvmfs/grid.desy.de/etc/profile.d/grid-ui-env.sh ] ; then
    echo "Sourcing DESY grid environment"
    source /cvmfs/grid.desy.de/etc/profile.d/grid-ui-env.sh
else
    echo "This is not DESY!"
fi

cd event_producer/crab-prod/

source /cvmfs/cms.cern.ch/common/crab-setup.sh
voms-proxy-init -rfc -voms cms -valid 192:00

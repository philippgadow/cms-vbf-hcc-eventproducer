# VBF H→cc Signal Generation

This directory contains the setup and tools for generating signal samples for the VBF H→cc analysis using the CMS computing infrastructure.

## Overview

Signal generation is performed using the CMSSW framework (version 14.0.19) in conjunction with CRAB (CMS Remote Analysis Builder) for distributed computing on the grid. The workflow involves:

1. Setting up the CMSSW environment inside an apptainer/singularity container
2. Configuring and submitting CRAB jobs for event generation
3. Monitoring job progress with mrCrabs

## Prerequisites

- Access to CERN computing infrastructure (AFS, CVMFS)
- Valid grid certificate and CMS VO membership
- Grid proxy for authentication

## Apptainer Container Requirement

**Important:** All operations must be performed inside an apptainer/singularity container to ensure:

- Consistent software environment across different systems
- Proper CMSSW dependencies and libraries (EL8/GCC12 toolchain)
- Compatibility with the grid computing infrastructure
- Isolation from host system variations

The container is automatically launched by the `setup.sh` script if not already running. Look for the `SINGULARITY_NAME` environment variable to confirm you're inside the container.

## Setup

Run the setup script to initialize the environment:

```bash
source setup.sh
```

This script will:
1. Check if you're inside the apptainer container and launch it if needed
2. Create/setup the CMSSW_14_0_19 release
3. Clone the event-producer repository
4. Configure the CRAB environment
5. Initialize your grid proxy (valid for 192 hours)

After the container starts, you must source the script again:
```bash
source setup.sh
```

## Signal Generation Workflow

The event generation is managed through CRAB jobs configured in:
```
CMSSW_14_0_19/src/event-producer/event_producer/crab-prod/
```

Key components:
- **Configuration files**: `FAKEMiniAODv2_cfg.py`, `crab_example_cfg.py`
- **Submission scripts**: `submit.sh`, `submitVBF.sh`, `submit_nano.sh`
- **Execution scripts**: `exe_2024.sh`, `exe_2024_Nano.sh`
- **Sample definitions**: `samples/` directory
- **Input fragments**: `inputs/` directory

### Submitting Jobs

Navigate to the CRAB production directory:
```bash
cd CMSSW_14_0_19/src/event-producer/event_producer/crab-prod/
```

Submit signal generation jobs using the provided scripts or the `crab.py` helper:
```bash
./crab.py --private-mc -p FAKEMiniAODv2_cfg.py --site T2_CH_CERN \
  -o /store/group/... -t RunIII2024Summer24 \
  -i samples/your_sample.conf -e exe_2024.sh \
  --script-args beginseed=0 -s EventBased -n 1000 \
  --max-units 1000000 --input-files inputs \
  --max-memory 10000 --num-cores 4 \
  --work-area crab_projects_RunIII2024Summer24_mc
```

See the [event-producer README](CMSSW_14_0_19/src/event-producer/event_producer/crab-prod/README.md) for detailed CRAB options.

## Monitoring with mrCrabs

**mrCrabs** is a monitoring tool for tracking the status of multiple CRAB jobs simultaneously. It provides:

- Real-time status updates for all submitted jobs
- Automatic resubmission of failed tasks
- Summary statistics (success rate, completion percentage)
- Interactive dashboard for job management

### Using mrCrabs

The mrCrabs tool is located in:
```
CMSSW_14_0_19/src/event-producer/event_producer/crab-prod/mrCrabs/
```

To monitor your jobs:
1. Ensure you're in the CRAB production directory with your work area
2. Launch mrCrabs to track all jobs in your work area
3. The tool will periodically check job status and provide updates

Regular monitoring helps identify and resolve issues quickly, ensuring efficient signal production.

## Grid Proxy Management

Your grid proxy must remain valid throughout the job execution. The setup script initializes a 192-hour proxy:

```bash
voms-proxy-init -rfc -voms cms -valid 192:00
```

Check proxy status:
```bash
voms-proxy-info
```

Renew if needed before expiration to avoid job failures.

## Storage

Generated events are stored on the grid storage at the location specified in your CRAB configuration (typically `/store/group/...`). Ensure you have write permissions to the destination.

## Troubleshooting

Common issues:

- **Not in container**: If commands fail, verify you're inside the singularity container
- **Expired proxy**: Renew your grid certificate proxy
- **CRAB errors**: Check job logs in the work area directories
- **Failed jobs**: Use mrCrabs to monitor and automatically resubmit failures

## Additional Resources

- [CRAB User Guide](https://twiki.cern.ch/twiki/bin/view/CMSPublic/SWGuideCrab)
- [CMSSW Documentation](https://cms-sw.github.io/)
- [Event Producer Repository](https://github.com/SWuchterl/event-producer)

# Economics of Power System Reliability and Planning

## Introduction
This project looks at how reliably a power system can meet demand when generators and transmission lines randomly fail. It uses Sequential Monte Carlo Simulation (SMCS) to model component failures over a full year (8760 hours), and an AC Optimal Power Flow (OPF) model with Minimum Load Curtailment (MLC) to find out how much load needs to be shed in each failed state. The main outputs are two reliability indices — Loss of Load Probability (LOLP) and Expected Energy Not Supplied (EENS) — along with an economic assessment of the cost of unserved energy.

The IEEE 24-bus Reliability Test System is used as the test network. Once the simulation is complete, a sensitivity analysis is carried out to identify which transmission branches have the biggest impact on reliability. The economic side is also covered, the cost of unserved energy is calculated using the Value of Lost Load (VoLL), and a Net Present Value (NPV) analysis is used to assess whether replacing the most critical branch is financially justified.

## Contextual Overview
The simulation follows this data flow:

SMCS Availability Matrix --> Hourly System State --> OPF-MLC Model -->
Load Curtailment --> Reliability Indices --> Economic Assessment

1. SMCS generates a 71x8760 availability matrix representing component states
2. For each hour, failed components are removed from the network
3. AC OPF with MLC finds minimum load curtailment needed
4. Results are aggregated into LOLP, EENS, and cost metrics

## Requirements
- MATLAB R2020a or later
- MATPOWER 7.0 or later (https://matpower.org)
- Statistics and Machine Learning Toolbox (MATLAB)

## Installation Instructions
1. Install MATLAB R2020a or later
2. Download and install MATPOWER 7.0:
   Visit https://matpower.org/download
   Extract the zip file
   In MATLAB, run: addpath(genpath('path/to/matpower'))
   Run: savepath to save for future sessions
3. Clone or download this repository into your MATLAB working directory
4. Ensure all .mat files are in the same folder as the scripts

## How to Run
1. Open MATLAB and navigate to the project folder
2. Ensure MATPOWER is on the MATLAB path
3. Run the main simulation script:
   run_simulation.m
4. Results will be saved automatically to IEEE24_FINAL_RESULTS.mat
   and LoadCurtailment_FINAL.xlsx

## File Structure
run_simulation.m                  # Main simulation script
run_mlc_loop.m                    # OPF-MLC loop function (8760 hours)
MLC_24bus_case.mat                # Base case MATPOWER model
status_matrix.mat                 # 71x8760 availability matrix (SMCS output)
GeneratedHourlyLoads_IEEE24.mat   # Hourly load multipliers
IEEE24_FINAL_RESULTS.mat          # Final validated reliability results
availability_results.mat          # Component availability statistics
Sensitivity_Progress.mat          # Sensitivity study progress
Sensitivity_Results_Final.mat     # Final sensitivity ranking results
LoadCurtailment_FINAL.xlsx        # 24x8760 load curtailment matrix
LoadCurtailment_FINAL_clean.xlsx  # Cleaned curtailment matrix (threshold 0.01 MW)

## Technical Details
Component failures modelled using two-state exponential distributions
Up/down times sampled as: t = -ln(U)/rate, where U ~ Uniform(0,1)
MLC formulated as AC OPF minimizing total load curtailment
Dispatchable loads represented as fictitious generators with VoLL = $10,000/MWh
Load multiplier normalized between 0.467 and 1.0
Convergence criterion: coefficient of variation < 0.05

## Known Issues and Future Improvements
Simulation currently models single-branch failures only; simultaneous multi-branch outages are not considered
Exponential failure distributions do not capture component ageing effects
Renewable energy sources and demand-side management are not included
Extended simulation periods or multiple runs would improve statistical precision

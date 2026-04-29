# third-year-individualproject


## Requirements
- MATLAB (R2020 or later)
- MATPOWER 7.0 or later
- IEEE 24-bus test case (included in MATPOWER)


## File Structure
run_simulation.m                    # Main simulation script
run_mlc_loop.m                      # OPF-MLC loop function (8760 hours)
MLC_24bus_case.mat                  # Base case MATPOWER model
status_matrix.mat                   # 71x8760 availability matrix (SMCS output)
GeneratedHourlyLoads_IEEE24.mat     # Hourly load multipliers
IEEE24_FINAL_RESULTS.mat            # Final validated reliability results
availability_results.mat            # Component availability statistics                                              # Contains: Summary table (71x5)
                                   # Failures, Repairs, DownHours,
                                     # Unavailability, Lambda_emp Sensitivity_Progress.mat            # Sensitivity study progress
                                     # Contains: EENS_sens, LOLP_sens,
                                     # delta_EENS, br (saved after each branch)
Sensitivity_Results_Final.mat       # Final sensitivity ranking results                                              # Contains: rank_idx, sorted_delta
LoadCurtailment_FINAL.xlsx          # 24x8760 load curtailment matrix
LoadCurtailment_FINAL_clean.xlsx    # Cleaned curtailment matrix
                                        # (threshold 0.01 MW applied)
## Note on MAT Files
All .mat files are MATLAB data files containing saved workspace variables. 
They are loaded using the load() command in MATLAB and do not contain code.

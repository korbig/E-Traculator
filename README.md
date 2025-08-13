# E-Traculator

This repository contains the MATLAB-based simulation code used to model and design electrified tractor drivetrains. The main script `Optimization.m` loads the necessary components, performs various calculations, and integrates different drivetrain models.

## Table of Contents
- [Installation](#installation)
- [Code Structure](#code-structure)
- [Usage](#Usage)
- [License](#license)
- [Contact](#contact)

## Installation

Installation of the Project
   ```bash
   git clone https://github.com/korbig/E-Traculator.git
   ```
Helpful GIT Commands:
![Unbenannt](https://github.com/user-attachments/assets/d7fbc8cb-6e67-448a-a313-aef13b5374fb)


## Code Structure
![250609_Implementation.pdf](https://github.com/user-attachments/files/21752237/250609_Implementation.pdf)


- **Optimization.m** - Main script to run the simulation to optimize for different drivetrain configurations.
   - **calculate_Energy.m** - cost function of optimization, determines the energy consumption on cycle
     - **load_inverter.m** - Script to load and configure the inverter model.
     - **load_motor.m** - Script to load and configure the electric motor model.
     - **load_cycle.m** - Script to load drive cycles for testing and validation.
     - **Drivetrain_Design.m** - Script to simulate a basic electrified drivetrain without gear shifting.
       - **Transmission_Mass_Inertia_Efficiency.m** - Script to calculate the transmission's mass, inertia, and efficiency.
       - **Gear_shift_map_xxx.m** - Script to define and handle gear-shifting logic.
       - **Mass_Cost_Transmission.m** - Script to calculate the transmission's cost and mass.
       - **Final_Drive.m** - Script for modeling the final drive components.
         - **Differential_calculation.m** - Script for differential modeling and calculation.
         - **Shaft_calculation.m** - Script to perform shaft strength and dynamics
     - **Longitudinal_init.m** - Initialize the longitudinal simulation.
        - **Longitudinal_sim.slx** - Simulink longitudinal tractor model.
        - **LDS_PostP.m** - Simulation data processing.
      
          
## Usage
Use `Optimization.m` to perform the optimization and `Single_Calculation.m` to calculate specific variants. 

## License 

## Contact

please contact us if you have any questions <br>

**Korbinian Götz** <br>
Email: korbinian.goetz@tum.de <br>
User Name: korbig <br>

**Lukas Mayr** <br>
Email:  L.Mayr@tum.de <br>
User Name: MayrLukas <br>

**Markus Pointner** <br>
Email: markus.pointner@tum.de <br>
User Name: MarkusPointner <br>



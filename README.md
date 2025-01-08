# E-Traculator

This repository contains the MATLAB-based simulation code used to model and design electrified tractor drivetrains. The main script `Run_simulation.m` loads the necessary components, performs various calculations, and integrates different drivetrain models.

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
<img width="779" alt="Bildschirmfoto 2024-10-16 um 13 34 24" src="https://github.com/user-attachments/assets/41188a3f-4d59-4ae0-aa0d-88847c4e0eaf">


- **Run_simulation.m** - Main script to run the simulation for different drivetrain configurations.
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
  - **Drivetrain_with_shift.m** - Script to simulate an electrified drivetrain with a shifting transmission.
## Usage
Use `Run_simulation.m` to simulate all feasilble variants and `Single_Calculation.m` to calculate specific variants. 
## Workflow
We follow a Feature Branch Workflow for version control.
![Bildschirmfoto 2024-10-16 um 13 58 44](https://github.com/user-attachments/assets/a54061e3-f95e-4796-bca6-b78ae52b5717)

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



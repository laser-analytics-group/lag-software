# rainSTORM

MATLAB program with a graphical interface for processing and reviewing single-molecule localisation microscopy (STORM/PALM) images. Includes a user guide (user-guide/).

**Download:** [rainstorm.zip](https://github.com/laser-analytics-group/lag-software/raw/main/downloads/rainstorm.zip)

**Authors and credits:** Eric Rees, Miklós Erdélyi, Gabriele Kaminski Schierle, Alex Knight, Clemens Kaminski. Developed with the Biophysics Group at the National Physical Laboratory and the University of Szeged.

**Please cite:** Rees EJ, Erdelyi M, Pinotsi D, Knight A, Metcalf D, Kaminski CF. Blind assessment of localisation microscope image resolution. Optical Nanoscopy 1:12 (2012). https://doi.org/10.1186/2192-2853-1-12

**Licence:** GNU LGPL v3 or later (see license_and_others/).

This is version 3.0. Newer versions (3.1.x, 4.0 beta) are maintained by our partners at the University of Szeged: https://titan.physx.u-szeged.hu/~adoptim/?page_id=582 . The older version 2.37 is in the downloads folder as [rainstorm-v2.37.zip](https://github.com/laser-analytics-group/lag-software/raw/main/downloads/rainstorm-v2.37.zip).

Provided as is, without warranty. Originally published on the Laser Analytics Group website (laser.ceb.cam.ac.uk).

---

## Original README

## rainSTORM

Image Processing scripts for Localisation Microscopy

Copyright (c) 2012, University of Cambridge
All rights reserved.

Authors: Eric Rees, Alex Knight, Clemens Kaminski.
University of Cambridge, and Biophysics Group NPL.


This program is free software: you can redistribute it and/or modify
it under the terms of the GNU Lesser General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU Lesser General Public License for more details.

You should have received a copy of the GNU Lesser General Public License
along with this program (in /license/gpl-3_0.txt and /license/lgpl-3_0.txt). 
If not, see <http://www.gnu.org/licenses/>.


-----------------------------------------------------------------  

## Acknowledgements

If this software is helpful, then
Please consider acknowledging or referencing the following paper:


Optical Nanoscopy 2012, 1:12 

Blind assessment of localisation microscope image resolution
Eric J Rees, Miklos Erdelyi, Dorothea Pinotsi, Alex Knight, 
Daniel Metcalf and Clemens F Kaminski 

doi:10.1186/2192-2853-1-12

This paper explains the "Precision Limit" of resolution that is 
evaluated by the rainSTORM software. Referencing it will also 
acknowledge the main authors of the software. 

## Notes

Note for general interest that the "rain" prefix of rainSTORM is not a
particular acronynm. It is simply a name to assist file organisation. 

 * the tifflib mex is part of MATLAB, and is only in this folder to speed up running without changing path properties. 

 * to be able to read nd2 format the bio imaging formats package is required. Download load the matlab toolbox, and extract the zip into externals subdirectory.

http://www.openmicroscopy.org/site/support/bio-formats5.1/

 * to run rainSTORM enter into the main directory of rainSTORM and run:

startup
rainSTROM






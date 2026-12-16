/**
 * Rename image name if image name contains ",",
 * since csv (comma separated values) file might be generated later.
 */


import qupath.lib.scripting.QP

import static qupath.lib.scripting.QP.*
import static qupath.lib.gui.scripting.QPEx.*

// #########################################
// Create a log file
// #########################################

// Load log and getTimeStamp functions
def loggingUtils = evaluate(
        new File(
                buildPathInProject(
                        "scripts",
                        "functions",
                        "logging_utils.groovy"
                )
        )
)

// Create a log file
logFile = new File(
        buildPathInProject(
                "02_log",
                "00_renameImageName.txt"
        )
)

// Create log folders if missing
logFile.parentFile.mkdirs()

def startTime = loggingUtils.getTimeStamp()

loggingUtils.log(
        "QuPath version: v${QP.VERSION}\nQuPath project version: v${project.version}",
        logFile
)

loggingUtils.log(
        "Start time: ${startTime}",
        logFile
)

// #########################################
// Set image type
// #########################################

setImageType('FLUORESCENCE')
loggingUtils.log(
        "Setting image type to FLUORESCENCE",
        logFile
)

// #########################################
// Rename image name
// #########################################

def imgName = currentImageName

loggingUtils.log(
        "Original image name: ${imgName}",
        logFile
)

imgNameNew = imgName.replace(",", "_")
projectEntry.setImageName(imgNameNew)

loggingUtils.log(
        "New image name: ${imgNameNew}",
        logFile
)

def endTime = loggingUtils.getTimeStamp()

loggingUtils.log(
        "Finish time: ${endTime}\n",
        logFile
)
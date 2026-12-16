/**
 * Remove nuclei < the 5th percentile and > the 99th percentile
 *
 * This script should be run only once,
 * since each run will delete detections with nucleusArea < the 5th percentile or > the 99th percentile.
 */

import qupath.lib.gui.tools.MeasurementExporter
import qupath.lib.scripting.QP

import java.text.SimpleDateFormat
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
                "04_removeLessThan5thAndLargerThan99thNuclearAreaCells.txt"
        )
)

// Create log folders if missing
logFile.parentFile.mkdirs()

loggingUtils.log(
        "QuPath version: v${QP.VERSION}\nQuPath project version: v${project.version}",
        logFile
)

loggingUtils.log(
        currentImageName,
        logFile
)

def startTime = loggingUtils.getTimeStamp()
loggingUtils.log(
        "Start time: ${startTime}",
        logFile
)

// #########################################
// Remove cells with nucleus area < the 5th percentile
// or > the 99th percentile.
// #########################################

def detections = detectionObjects

def nucleusArea = detections.collect{
    measurement(it, 'Nucleus: Area µm^2')
}

Collections.sort(nucleusArea) // Sort nuclear areas (min to max).

// Calculate the 5th percentile
def nucleusArea5thIndex = Math.round(nucleusArea.size() * 0.05).toInteger()
def nucleusArea5thPercentile = nucleusArea[nucleusArea5thIndex - 1] // 0-based

loggingUtils.log(
        "Minimum nucleus area is: ${nucleusArea.min()}",
        logFile
)

loggingUtils.log(
        "The 5th percentile index is: ${nucleusArea5thIndex}",
        logFile
)

loggingUtils.log(
        "The 5th percentile nucleus area is: ${nucleusArea5thPercentile}",
        logFile
)

// Calculate the 99th percentile
def nucleusArea99thIndex = Math.round(nucleusArea.size() * 0.99).toInteger()
def nucleusArea99thPercentile = nucleusArea[nucleusArea99thIndex - 1] // 0-based

loggingUtils.log(
        "Maximum nucleus area is: ${nucleusArea.max()}",
        logFile
)

loggingUtils.log(
        "The 99th percentile index is: ${nucleusArea99thIndex}",
        logFile
)

loggingUtils.log(
        "The 99th percentile nucleus area is: ${nucleusArea99thPercentile}",
        logFile
)

// Delete cells
def toBeDeleted = detections.findAll{
    measurement(it, 'Nucleus: Area µm^2') < nucleusArea5thPercentile ||
            measurement(it, 'Nucleus: Area µm^2') > nucleusArea99thPercentile
}

loggingUtils.log(
        "The number going to be deleted: ${toBeDeleted.size()}",
        logFile
)

removeObjects(toBeDeleted)

// #########################################
// Write detections count post removing to a file
// #########################################

def tissueAnnoDetectRemovePath = new File(
        buildPathInProject(
                "03_enumeration",
                "03_removeLessThan5thAndLargerThan99thNuclearAreaCells.csv"
        )
)

// Create parent directory if missing
tissueAnnoDetectRemovePath.parentFile.mkdirs()

// Create header if file is missing
if (!tissueAnnoDetectRemovePath.exists()) {
    tissueAnnoDetectRemovePath.text = "img_name,anno_name,num_detections,time\n"
}

annotations = annotationObjects
detections = null
def imgName = currentImageNameWithoutExtension

for (annotation in annotations) {
    def annoName = annotation.name
    def detectNum = annotation.childObjects.size()
    tissueAnnoDetectRemovePath.append(
            "${imgName},${annoName},${detectNum},${loggingUtils.getTimeStamp()}\n"
    )
}

loggingUtils.log(
        "Detection counts (post removing 5 and 99 percentiles) of each annotation were wrote to file: ${tissueAnnoDetectRemovePath}",
        logFile
)

def endTime = loggingUtils.getTimeStamp()

loggingUtils.log(
        "Finish time: ${endTime}\n",
        logFile
)
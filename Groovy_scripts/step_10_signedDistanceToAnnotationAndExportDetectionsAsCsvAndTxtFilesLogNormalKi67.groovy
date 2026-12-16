/**
 * Signed distance to annotation and export
 *
 * Note:
 * The exported folder is shorted from "10_detectionsSignedDistanceLogNormal"
 * to "10_signedDistance", otherwise
 * the file path will be too long to be read by R.
 */

import qupath.lib.gui.tools.MeasurementExporter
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
                "12_signedDistanceToAnnotationAndExportDetectionsAsCsvAndTxtFilesLogNormal.txt"
        )
)

// Create log folders if missing
logFile.parentFile.mkdirs()

def startTime = loggingUtils.getTimeStamp()

loggingUtils.log(
        "QuPath version: v${QP.VERSION}\nQuPath project version: v${project.version}",
        logFile
)

def imgName = currentImageName

loggingUtils.log(
        imgName,
        logFile
)

loggingUtils.log(
        "Start time: ${startTime}",
        logFile
)

// #########################################
// Signed distance
// #########################################

detectionToAnnotationDistancesSigned(true)
fireHierarchyUpdate()
projectEntry.saveImageData(currentImageData)

// #########################################
// Export all detections as comma-separated file (.csv)
// #########################################

// Make the current image name as a list
def entryList = [projectEntry]

// Separate each measurement value in the output file with ","
def separator = ","

def csvName = "${currentImageNameWithoutExtension}_detectionsSignedDistanceLogNormal.csv"

def csvOutputFile = new File(
        buildPathInProject(
                "10_signedDistance",
                csvName
        )
)

// Create folders if missing
csvOutputFile.parentFile.mkdirs()

// Create the measurementExporter and start the export
def exporter = new MeasurementExporter()
        .imageList(entryList)
        .separator(separator)
        .allDetections()
        .exportMeasurements(csvOutputFile)

loggingUtils.log(
        "${csvOutputFile} saved.",
        logFile
)

// #########################################
// Export all detections as tab-separated file (.txt)
// #########################################

def txtName = "${currentImageNameWithoutExtension}_detectionsSignedDistanceLogNormal.txt"
def txtOutputFile = new File(
        buildPathInProject(
                "10_detectionsSignedDistanceLogNormal",
                txtName
        )
)

saveDetectionMeasurements("${txtOutputFile}")

loggingUtils.log(
        "${txtOutputFile} saved.",
        logFile
)

def endTime = loggingUtils.getTimeStamp()

loggingUtils.log(
        "Finish time: ${endTime}\n",
        logFile
)
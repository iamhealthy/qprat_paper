/**
 * Export detections as csv and text files
 *
 * Code reference:
 * https://forum.image.sc/t/qupath-saving-filtered-detectiontable-with-measurementexporter-for-current-image-only/41328/2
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
                "05_exportDetectionsAsCsvAndTsv.txt"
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
// Export all detections as comma-separated file (.csv)
// #########################################

// Make the current image name as a list
def entryList = [projectEntry]

// Separate each measurement value in the output file with ","
def separator = ","

def csvName = "${currentImageName}_detections.csv"

def csvOutputFile = new File(
        buildPathInProject(
                "04_detections",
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

def txtName = "${currentImageName}_detections.txt"
def txtOutputFile = new File(
        buildPathInProject(
                "04_detections",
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
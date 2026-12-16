/**
 * Set the classification of detections/cells based on image-specific threshold
 * which was calculated using a log-normal approach.
 *
 * Log-normal approach: https://pubmed.ncbi.nlm.nih.gov/40980692/
 *
 * Note:
 * When "run for project", you could just select qualified images (e.g., exclude those being out of focus)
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
                "11_setClassificationOfDetectionsLogNormal.txt"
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
// Set classification of detections
// #########################################
resetDetectionClassifications()

def pndrg1 = "pNDRG1"
def pndrg1Column = "Cell: pNDRG1: Max"

def cytokeratin = "cytokeratin"
def cytokeratinColumn = "Cytoplasm: cytokeratin: Median"

def pndrg1ThresholdPath = buildPathInProject(
        "09_detectionsThresholdLogNormal",
        "pNDRG1_lognormal_params_percentile_threshold.txt"
)
def cytokeratinThresholdPath = buildPathInProject(
        "09_detectionsThresholdLogNormal",
        "cytokeratin_lognormal_params_percentile_threshold.txt"
)

// Load readTxt function and read
def txtUtils = evaluate(
        new File(
                buildPathInProject(
                        "scripts",
                        "functions",
                        "csv_utils.groovy"
                )
        )
)

def pndrg1Threshold = txtUtils.readTxt(pndrg1ThresholdPath)
def cytokeratinThreshold = txtUtils.readTxt(cytokeratinThresholdPath)

// Get the threshold
def imgNameList = pndrg1Threshold.collect { row ->
    row["Image"]
}

def imgNameSuffixIndex = imgNameList.indexOf("${imgName}_detections".toString()) // since imgNameList are ended with `_detections`

if (imgNameSuffixIndex != -1) {
    def imgNamepndrg1Threshold = pndrg1Threshold.collect {row ->
        row["threshold"]
    }[imgNameSuffixIndex]

    def imgNameCytokeratinThreshold = cytokeratinThreshold.collect {row ->
        row["threshold"]
    }[imgNameSuffixIndex]

    def imgNamepndrg1ThresholdDouble = imgNamepndrg1Threshold.toDouble()
    def imgNameCytokeratinThresholdDouble = imgNameCytokeratinThreshold.toDouble()

    loggingUtils.log(
            "pndrg1Threshold: ${imgNamepndrg1ThresholdDouble}",
            logFile
    )
    loggingUtils.log(
            "cytokeratinThreshold: ${imgNameCytokeratinThresholdDouble}",
            logFile
    )

// Set the classification of cells with cellular max (pndrg1) >= imgNamepndrg1ThresholdDouble
// Set the classification of cells with cytoplasmic median (cytokeratin) >= imgNameCytokeratinThresholdDouble
    def detections = detectionObjects

    detections.each {
        if (it.measurements[pndrg1Column] >= imgNamepndrg1ThresholdDouble) {
            it.setPathClass(
                    getPathClass("${pndrg1}+")
            )
        } else {
            it.setPathClass(
                    getPathClass("${pndrg1}-")
            )
        }

        def objectClass = it.getPathClass().toString()

        if (it.measurements[cytokeratinColumn] >= imgNameCytokeratinThresholdDouble) {

            objectAccumulatedClass = "${objectClass} ${cytokeratin}+"
            it.setPathClass(
                    getPathClass("${objectAccumulatedClass}")
            )
        } else {
            objectAccumulatedClass = "${objectClass} ${cytokeratin}-"
            it.setPathClass(
                    getPathClass("${objectAccumulatedClass}")
            )
        }
    }
}

// #########################################
// Write classification enumeration to a file
// #########################################

// Enumeration
def classificationCount = cellObjects
    .collect {it.getPathClass() ?.toString() ?: "Unclassified"}
    .countBy {it}

loggingUtils.log(
        classificationCount,
        logFile
)

def classificationEnumerationPath = new File(
        buildPathInProject(
                "03_enumeration",
                "05_classificationEnumerationLogNormal.csv"
        )
)

// Create parent directory if missing
classificationEnumerationPath.parentFile.mkdirs()

// Create header if file is missing
if (!classificationEnumerationPath.exists()) {
    classificationEnumerationPath.text = "img_name,classification,number,time\n"
}

classificationCount.each {
    classificationEnumerationPath.append(
            "${imgName},${it.key},${it.value},${loggingUtils.getTimeStamp()}\n"
    )
}

def endTime = loggingUtils.getTimeStamp()

loggingUtils.log(
        "Finish time: ${endTime}\n",
        logFile
)
/**
 * Set the classification of detections/cells based on image-specific threshold
 * which was calculated using the R package qprat.
 *
 * qprat: https://github.com/iamhealthy/qprat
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
                "06_setClassificationOfDetections.txt"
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
def pndrg1 = "pNDRG1"
def pndrg1Column = "Cell: pNDRG1: Max"

def cytokeratin = "cytokeratin"
def cytokeratinColumn = "Cytoplasm: cytokeratin: Median"

def pndrg1ThresholdPath = buildPathInProject(
        "05_detectionsThreshold",
        "df_pndrg1_align_threshold.txt"
)
def cytokeratinThresholdPath = buildPathInProject(
        "05_detectionsThreshold",
        "df_cytokeratin_align_threshold.txt"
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

def imgNameSuffixIndex = imgNameList.indexOf(imgName)

if (imgNameSuffixIndex != -1) {
    def imgNamePndrg1Threshold = pndrg1Threshold.collect {row ->
        row["threshold"]
    }[imgNameSuffixIndex]

    def imgNameCytokeratinThreshold = cytokeratinThreshold.collect {row ->
        row["threshold"]
    }[imgNameSuffixIndex]

    def imgNamePndrg1ThresholdDouble = imgNamePndrg1Threshold.toDouble()
    def imgNameCytokeratinThresholdDouble = imgNameCytokeratinThreshold.toDouble()

    loggingUtils.log(
            "pndrg1Threshold: ${imgNamePndrg1ThresholdDouble}",
            logFile
    )
    loggingUtils.log(
            "cytokeratinThreshold: ${imgNameCytokeratinThresholdDouble}",
            logFile
    )

// Set the classification of cells with cellular max (pNDRG1) >= imgNamePndrg1ThresholdDouble
// Set the classification of cells with cytoplasmic median (cytokeratin) >= imgNameCytokeratinThresholdDouble
    def detections = detectionObjects

    detections.each {
        if (it.measurements[pndrg1Column] >= imgNamePndrg1ThresholdDouble) {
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
                "04_classificationEnumeration.csv"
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
/**
 * Tissue annotation
 */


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
                "02_tissueAnnotation.txt"
        )
)

// Create log folders if missing
logFile.parentFile.mkdirs()

loggingUtils.log(
        "QuPath version: v${QP.VERSION}\nQuPath project version: v${project.version}",
        logFile
)

def imgName = currentImageNameWithoutExtension
def startTime = loggingUtils.getTimeStamp()

loggingUtils.log(
        imgName,
        logFile
)

loggingUtils.log(
        "Start time: ${startTime}",
        logFile
)

// #########################################
// Create tissue annotation
// #########################################

// Set minimum object size: 1,500,000 um^2 for inhibiting the creation of sporadic objects.
// Set minimum hole size: 1,500,000 um^2 for inhibiting the creation of any holes within tissue.
createAnnotationsFromPixelClassifier(
        "01_tissueSelectionBasedOnMaxChannels", // pixel classifier
        1500000.0, // minimum object size in um^2
        1500000.0, // minimum hole size in um^2
        "SPLIT" // split objects
)

// Set names to annotations
def annotations = annotationObjects

annotations.eachWithIndex{ PathObject entry, int i ->
    entry.setName("anno_${i}")
}

def tissueAnnoFinishTime = loggingUtils.getTimeStamp()

loggingUtils.log(
        "Tissue annotation finish time: ${tissueAnnoFinishTime}",
        logFile
)

// #########################################
// Count the number of actual annotations
// #########################################

def annotationCount = annotations.size()

loggingUtils.log(
        "Tissue annotation #: ${annotationCount}",
        logFile
)

// #########################################
// Write annotations count to a file
// #########################################

def tissueAnnoPath = new File(
        buildPathInProject(
                "03_enumeration",
                "01_tissueAnnotations.csv"
        )
)

// Create parent directory if missing
tissueAnnoPath.parentFile.mkdirs()

// Create header if file is missing
if (!tissueAnnoPath.exists()) {
    tissueAnnoPath.text = "img_name,num_annotations,time\n"
}

def numAnnotations = annotations.size()

tissueAnnoPath.append(
        "${imgName},${numAnnotations},${loggingUtils.getTimeStamp()}\n"
)

loggingUtils.log(
        "Annotation counts are wrote to file: ${tissueAnnoPath}",
        logFile
)

def endTime = loggingUtils.getTimeStamp()

loggingUtils.log(
        "Finish time: ${endTime}\n",
        logFile
)
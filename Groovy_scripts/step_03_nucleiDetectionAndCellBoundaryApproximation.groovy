/**
 * Nuclei detection and cell boundary approximation
 *
 * This script provides a general template for cell detection using StarDist in QuPath.
 * This example assumes you have fluorescence image, which has a channel called 'DAPI'
 * showing nuclei.
 *
 * If you use this in published work, please remember to cite *both*:
 *  - the original StarDist paper (https://doi.org/10.48550/arXiv.1806.03535)
 *  - the original QuPath paper (https://doi.org/10.1038/s41598-017-17204-5)
 *
 * There are lots of options to customize the detection - this script shows some
 * of the main ones. Check out other scripts and the QuPath docs for more info.
 */

import qupath.ext.stardist.StarDist2D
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
                "03_nucleiDetectionAndCellBoundaryApproximation.txt"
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
// Read StarDist model path file
// #########################################

// Load readCsv function
def csvUtils = evaluate(
        new File(
                buildPathInProject(
                        "scripts",
                        "functions",
                        "csv_utils.groovy"
                )
        )
)

stardistConfigPath = buildPathInProject(
        "01_config",
        "stardist_config.csv"
)

def stardistConfig = csvUtils.readCsv(stardistConfigPath)

// #########################################
// Cell detection
// #########################################

// IMPORTANT! Replace this with the path to your StarDist model
// that takes a single channel as input (e.g. dsb2018_heavy_augment.pb)
// You can find some at https://github.com/qupath/models
// (Check credit & reuse info before downloading)

def modelPath = stardistConfig.stardist_model_path[0].toString()
def channel = stardistConfig.channel[0].toString()
def pixelSize = stardistConfig.pixel_size[0].toDouble()
def threshold = stardistConfig.threshold[0].toDouble()
def cellExpansion = stardistConfig.cell_expansion[0].toDouble()

loggingUtils.log(
        "Path of StarDist model: ${modelPath}",
        logFile
)

loggingUtils.log(
        "Channel used for cell detection: ${channel}",
        logFile
)

loggingUtils.log(
        "Pixel size: ${pixelSize}",
        logFile
)

loggingUtils.log(
        "Probalility (detection) threshold: ${threshold}",
        logFile
)

loggingUtils.log(
        "Expansion of nuclei to approximate cell boundaries: ${cellExpansion}",
        logFile
)

// Customize how the StarDist detection should be applied
// Here some reasonable default options are specified
def stardist = StarDist2D
    .builder(modelPath)
    .channels(channel)             // Extract channel called 'DAPI'
    .normalizePercentiles(1, 99)   // Percentile normalization
    .threshold(threshold)          // Probability (detection) threshold
    .pixelSize(pixelSize)          // Resolution for detection
    .cellExpansion(cellExpansion)  // Expand nuclei to approximate cell boundaries
    .measureShape()                // Add shape measurements
    .measureIntensity()            // Add cell measurements (in all compartments)
    .includeProbability(true)      // Add probability as a measurement (enables later filtering)
    .build()
	
// Define which objects will be used as the 'parents' for detection
// Use QP.getAnnotationObjects() if you want to use all annotations, rather than selected objects
def pathObjects = annotationObjects

def imgName = currentImageNameWithoutExtension

def imageData = currentImageData

if (pathObjects.isEmpty()) {
    logger.error("No parent objects are selected!")
    return
}

stardist.detectObjects(imageData, pathObjects)

stardist.close() // This can help clean up & regain memory

// #########################################
// Write detections count to a file
// #########################################

def tissuAnnoDetectPath = new File(
        buildPathInProject(
                "03_enumeration",
                "02_nucleiDetectionAndCellBoundaryApproximation.csv"
        )
)

// Create parent directory if missing
tissuAnnoDetectPath.parentFile.mkdirs()

// Create header if file is missing
if (!tissuAnnoDetectPath.exists()) {
    tissuAnnoDetectPath.text = "img_name,anno_name,num_detections,time\n"
}

def annotations = annotationObjects

for (annotation in annotations) {
    def annoName = annotation.name
    def detectNum = annotation.childObjects.size()
    tissuAnnoDetectPath.append(
            "${imgName},${annoName},${detectNum},${loggingUtils.getTimeStamp()}\n"
    )
}

loggingUtils.log(
        "Detection counts of each annotation were wrote to file: ${tissuAnnoDetectPath}",
        logFile
)

// #########################################
// Remove cell detections touching annotation bounds
// #########################################

selectAnnotations()
removeChildObjectsTouchingSelectedBounds {it.isDetection()}

// #########################################
// Write detections count post removing ChildObjectsTouchingSelectedBounds to a file
// #########################################

def tissuAnnoDetectPostPath = new File(
        buildPathInProject(
                "03_enumeration",
                "02_nucleiDetectionAndCellBoundaryApproximation_post_removeChildObjectsTouchingSelectedBounds.csv"
        )
)

// Create parent directory if missing
tissuAnnoDetectPostPath.parentFile.mkdirs()

// Create header if file is missing
if (!tissuAnnoDetectPostPath.exists()) {
    tissuAnnoDetectPostPath.text = "img_name,anno_name,num_detections,time\n"
}

for (annotation in annotations) {
    def annoName = annotation.name
    def detectNum = annotation.childObjects.size()
    tissuAnnoDetectPostPath.append(
            "${imgName},${annoName},${detectNum},${loggingUtils.getTimeStamp()}\n"
    )
}

loggingUtils.log(
        "Detection counts (post removeChildObjectsTouchingSelectedBounds) of each annotation were wrote to file: ${tissuAnnoDetectPostPath}",
        logFile
)

def endTime = loggingUtils.getTimeStamp()

loggingUtils.log(
        "Finish time: ${endTime}\n",
        logFile
)
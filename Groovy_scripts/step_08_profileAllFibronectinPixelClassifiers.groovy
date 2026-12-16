/**
 * Profile all fibronectin pixel classifiers,
 * which are generated using the R package qprat.
 *
 * qprat: https://github.com/iamhealthy/qprat
 *
 * Note:
 * Open an image, and run this script once.
 * DO NOT `run for project`.
 *
 * For QuPath v0.7.1, you may notice error message in the console of script editor,
 * it is OK since the viewer could be saved.
 * https://forum.image.sc/t/error-execution-exception-in-paintregioncompletely/123529
 */

import qupath.lib.regions.RegionRequest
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
                "08_profileAllFibronectinPixelClassifiers.txt"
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
// Profile all fibronectin pixel classifiers
// #########################################

def imageListName = project.imageList.imageName
def index =  imageListName.indexOf(imgName) + 1

// Get the list of json classifiers relevant to the current image
def dir = makeFileInProject(
        "classifiers",
        "pixel_classifiers"
)

def fibronectinPixelClassifiers = dir.listFiles().findAll {
    it.isFile() &&
            it.name.startsWith("02_img${index}") &&
            it.name.endsWith(".json") &&
            !it.name.contains("Template")
}

// Just select the channel "fibronectin", which is used for stroma identification
def channels = currentViewer.imageDisplay.availableChannels()

channels.each {
    currentViewer.imageDisplay.setChannelSelected(it, false) // Deselect all channels first
}

// Select the channel needing to be displayed
def channel = channels.find {
    it.name.startsWith("fibronectin")
}

currentViewer.imageDisplay.setChannelSelected(channel, true)

resetSelection() // deselect all objects

// Loop through to create stroma+ annotations based on each pixel classifier
// and save the images for later visual inspection

fibronectinPixelClassifiers.eachWithIndex { def file, int i ->
    def basenameWithoutExtension = file.name - ".json"

    // Selecte the annotation with classification "tissue"
    def annotations = annotationObjects

    def annotationTissue = annotations.find {it ->
        it.pathClass.toString() == "tissue"
    }

    selectObjects(annotationTissue)

    // Create annotation with the classification "stroma+"
    createAnnotationsFromPixelClassifier(
            basenameWithoutExtension,
            0.0,
            100000.0
    )

    // Export "tissue" annotation with overlay
    def annoTissueROI = annotationTissue.ROI
    def downsample = 16

    def annoRequest = RegionRequest.createInstance(
            currentServer.path,
            downsample,
            annoTissueROI
    )

    def imgPathWithOverlay = buildPathInProject(
            "07_stromaSelectionsImages",
            "${basenameWithoutExtension}.png"
    )

    loggingUtils.log(
            imgPathWithOverlay,
            logFile
    )

    mkdirs(imgPathWithOverlay)

    writeRenderedImageRegion(
            currentViewer,
            annoRequest,
            imgPathWithOverlay
    )
    resetSelection()

    def annotationsUpdate = annotationObjects

    // Selecte the annotation with classification "stroma+" and remove
    def annotationStroma = annotationsUpdate.find {it ->
        it.pathClass.toString() == "stroma+"
    }
    selectObjects(annotationStroma)
    removeSelectedObjects()
}

def endTime = loggingUtils.getTimeStamp()

loggingUtils.log(
        "Finish time: ${endTime}\n",
        logFile
)
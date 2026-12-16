/**
 * Profile specific fibronectin pixel classifier (the dataset pNDRG1)
 *
 * After profiling all possible fibronectin pixel classifiers,
 * pixel classifications with fixed sigma (i.e. 10) and threshold (4th threshold) are selected.
 *
 * Note:
 * Do open the 1st image in Viewer.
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
                "09_profileSpecificFibronectinPixelClassifier.txt"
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
// Profile specific fibronectin pixel classifier
// #########################################

def imageListName = project.imageList.imageName
def index = imageListName.indexOf(imgName) + 1
def sigmaNumber = "Sigma10Threshold"
def whichThreshold = 3 // 4th tested threshold (count from 0)

// Get the cognate json classifiers with fixed sigma and threshold
def dir = makeFileInProject(
        "classifiers",
        "pixel_classifiers"
)

def fibronectinPixelClassifier = dir.listFiles().findAll {
    it.isFile() &&
            it.name.startsWith("02_img${index}Fibronectin") &&
            it.name.endsWith(".json") &&
            it.name.contains(sigmaNumber) &&
            !it.name.contains("Template")
}[whichThreshold]

if (fibronectinPixelClassifier != null) {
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

    // Create annotation with the classification "stroma+"
    def fileWithoutExtension = fibronectinPixelClassifier.name - ".json"

    loggingUtils.log(
            "Fibronectin pixel classifier: ${fileWithoutExtension}",
            logFile
    )

    selectObjectsByClassification("tissue")

    createAnnotationsFromPixelClassifier(
            fileWithoutExtension,
            0.0,
            100000.0
    )

    def endTime = loggingUtils.getTimeStamp()

    loggingUtils.log(
            "Finish time: ${endTime}\n",
            logFile
    )
} else {
    loggingUtils.log(
            "fibronectinPixelClassifier does not exist!!!\n",
            logFile
    )
}
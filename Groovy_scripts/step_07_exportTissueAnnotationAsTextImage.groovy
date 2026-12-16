/**
 * Export tissue annotation as text image
 *
 * Note:
 * Do double-click the 1st image, and let it appear in the viewer.
 */


import qupath.lib.scripting.QP

import static qupath.lib.scripting.QP.*
import static qupath.lib.gui.scripting.QPEx.*

// https://forum.image.sc/t/interfaces-cant-be-instantiated/123512/2
new qupath.lib.images.servers.downsamples.DownsampleCalculators()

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
                "07_exportTissueAnnotationAsTextImage.txt"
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
// Export tissue annotation as text image
// #########################################

// Clarify some info
def channelBlur = "FibronectinBlur"
def className = "tissue"
def gaussianBlurSigmas = [5, 10, 15, 20]
def downSample = 8.0

loggingUtils.log(
        "Gaussian Blur Sigmas tested: ${gaussianBlurSigmas}\nDownsample: ${downSample}",
        logFile
)

for (sigma in gaussianBlurSigmas) {
        // Create file name
        def imgNameChannelBlurFile = "${currentImageNameWithoutExtension}${channelBlur}Sigma${sigma}.csv"

        def csvOutputFile = new File(
                buildPathInProject(
                        "06_textImage",
                        imgNameChannelBlurFile
                )
        )

        // Create folders if missing
        csvOutputFile.parentFile.mkdirs()

        csvOutputFile_1 = csvOutputFile.toString().replace("\\", "/")

        // Select annotation with a class name
        selectObjectsByClassification("${className}")

        // Save text image
        qupath.imagej.gui.scripts.ImageJScriptRunner.fromMap(
                text: """
                setBackgroundColor(0, 0, 0);
                run("Clear Outside");
                run("Gaussian Blur...", "sigma=${sigma}");
                saveAs("Text Image", "${csvOutputFile_1}")
                """.toString(),
                channels: [[channelName: "fibronectin"]],
                downsample: [
                        downsampleType: "fixed",
                        downsample: downSample
                ],
                padding: 0,
                setRoi: true,
                setOverlay: false,
                closeOpenImages: false,
                clearChildObjects: false,
                activeRoiObjectType: "NONE",
                overlayRoiObjectType: "NONE",
                applyToObjects: "SELECTED",
                addToWorkflow: true,
                nThreads: 1
        ).run()
}

def endTime = loggingUtils.getTimeStamp()

loggingUtils.log(
        "Finish time: ${endTime}\n",
        logFile
)
/**
 * Rename channel names and reset channel colors if needed
 *
 * Code reference:
 * https://qupath.readthedocs.io/en/stable/docs/tutorials/multiplex_analysis.html#set-up-the-channel-names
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
                "01_renameChannelNamesAndResetChannelColors.txt"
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
// Read channel config file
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

configPath = buildPathInProject(
        "01_config",
        "channel_config_pndrg1.csv"
)

def channels = csvUtils.readCsv(configPath)

loggingUtils.log(
        "Number of channels: ${channels.size()}",
        logFile
)

// #########################################
// Set image type
// #########################################

setImageType('FLUORESCENCE')
loggingUtils.log(
        "Setting image type to FLUORESCENCE",
        logFile
)

// #########################################
// Set channel names
// #########################################

// Relevant to specific study (for names and the number of names)
def channelNames = channels.collect {
    it.name
}

setChannelNames(*channelNames)

loggingUtils.log(
        "Channel names reset: ${channelNames}",
        logFile
)

// #########################################
// Set channel colors
// #########################################

def channelColors = channels.collect {
    makeARGB(
            255,
            it.r as int,
            it.g as int,
            it.b as int
    )
}

setChannelColors(*channelColors)

loggingUtils.log(
        "Channel colors reset",
        logFile
)

loggingUtils.log(
        "${imgName}: Done!",
        logFile
)

def endTime = loggingUtils.getTimeStamp()

loggingUtils.log(
        "Finish time: ${endTime}\n",
        logFile
)
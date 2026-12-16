import java.text.SimpleDateFormat

def getTimeStamp = {
    def format = new SimpleDateFormat(
            "yyyy-MM-dd HH:mm:ss"
    )

    format.format(new Date())
}

def log = { message, file ->
    file.append(message + "\n")

    println message
}

return [
        getTimeStamp: getTimeStamp,
        log: log
]
def readCsv = { String path ->
    def lines = new File(path).readLines()
    def header = lines[0].split(",")*.trim()

    return lines[1..-1].collect { line ->
        def values = line.split(",")*.trim()

        [header, values].transpose().collectEntries()
    }
}

def readTxt = { String path ->
    def lines = new File(path).readLines()
    def header = lines[0].split("\t")*.trim()

    return lines[1..-1].collect {line ->
        def values = line.split("\t")*.trim()

        [header, values].transpose().collectEntries()
    }
}

return [
        readCsv: readCsv,
        readTxt: readTxt
]
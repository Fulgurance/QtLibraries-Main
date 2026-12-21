class Target < ISM::Software
    
    def prepare
        @buildDirectory = true
        super
    end
    
    def configure
        super

        runCmakeCommand(arguments:      "-B #{buildDirectoryPath}   \
                                        -G Ninja",
                        path:           mainWorkDirectoryPath)
    end

    def build
        super

        runCmakeCommand(arguments:      "--build #{buildDirectoryPath}",
                        path:           mainWorkDirectoryPath)
    end

    def prepareInstallation
        super

        runCmakeCommand(arguments:      "--install #{buildDirectoryPath}",
                        path:           mainWorkDirectoryPath,
                        environment:    {"DESTDIR" => "#{builtSoftwareDirectoryPath}#{rootPath}"})

        makeDirectory("#{builtSoftwareDirectoryPath}#{rootPath}usr/share/pixmaps")
        makeDirectory("#{builtSoftwareDirectoryPath}#{rootPath}usr/share/applications")

        if option("Qdbusviewer")
            copyFile("#{buildDirectoryPath}/src/qdbus/qdbusviewer/images/qdbusviewer-128.png","#{builtSoftwareDirectoryPath}#{rootPath}usr/share/pixmaps/qdbusviewer-qt#{majorVersion}.png")
            qdbusviewerData = <<-CODE
            [Desktop Entry]
            Name=Qt#{majorVersion} QDbusViewer
            GenericName=D-Bus Debugger
            Comment=Debug D-Bus applications
            Exec=/usr/bin/qt#{majorVersion}/qdbusviewer
            Icon=qdbusviewer-qt#{majorVersion}.png
            Terminal=false
            Encoding=UTF-8
            Type=Application
            Categories=Qt;Development;Debugger;
            CODE
            fileWriteData("#{builtSoftwareDirectoryPath}#{rootPath}usr/share/applications/qdbusviewer-qt#{majorVersion}.desktop",qdbusviewerData)
        else
            deleteFile("#{builtSoftwareDirectoryPath}#{rootPath}/usr/bin/qt#{majorVersion}/qdbusviewer")
        end

        makeDirectory("#{builtSoftwareDirectoryPath}#{rootPath}/usr/bin")

        directoryContent("#{builtSoftwareDirectoryPath}#{rootPath}/usr/bin/qt#{majorVersion}").each do |filePath|
            fileName = File.basename(filePath)

            if fileName == "qmake#{majorVersion}" || fileName == "qtpaths#{majorVersion}"
                next
            end

            linkName = case fileName
                       when "qmake", "qtpaths"
                           "#{fileName}#{majorVersion}"
                       else
                           "#{fileName}-qt#{majorVersion}"
                       end

            makeLink(   target: "/usr/bin/qt#{majorVersion}/#{fileName}",
                        path:   "#{builtSoftwareDirectoryPath}#{rootPath}/usr/bin/#{linkName}",
                        type:   :symbolicLink)
        end
    end

end

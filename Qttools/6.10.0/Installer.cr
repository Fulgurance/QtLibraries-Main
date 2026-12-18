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
            Name=Qt5 QDbusViewer
            GenericName=D-Bus Debugger
            Comment=Debug D-Bus applications
            Exec=/usr/qt#{majorVersion}/bin/qdbusviewer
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

        if isGreatestVersion
            directoryContent("#{builtSoftwareDirectoryPath}#{rootPath}/usr/bin/qt#{majorVersion}", matchHidden: true).each do |filePath|
                fileName = filePath.lchop(filePath[0..filePath.rindex("/")])
                makeLink(   target: "/usr/bin/qt#{majorVersion}/#{fileName}",
                            path:   "#{builtSoftwareDirectoryPath}#{rootPath}/usr/bin/#{fileName}",
                            type:   :symbolicLinkByOverwrite)
            end
        end
    end

end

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

        if option("Assistant")
            copyFile(   "#{buildDirectoryPath}/src/assistant/assistant/images/assistant-128.png",
                        "#{builtSoftwareDirectoryPath}#{rootPath}usr/share/pixmaps/assistant-qt#{majorVersion}.png")
            assistantData = <<-CODE
            [Desktop Entry]
            Name=Qt#{majorVersion} Assistant
            Comment=Shows Qt#{majorVersion} documentation and examples
            Exec=/usr/bin/qt#{majorVersion}/assistant
            Icon=assistant-qt#{majorVersion}.png
            Terminal=false
            Encoding=UTF-8
            Type=Application
            Categories=Qt;Development;Documentation;
            CODE
            fileWriteData("#{builtSoftwareDirectoryPath}#{rootPath}usr/share/applications/assistant-qt#{majorVersion}.desktop",assistantData)
        else
            deleteFile("#{builtSoftwareDirectoryPath}#{rootPath}/usr/bin/qt#{majorVersion}/assistant")
        end
        if option("Designer")
            copyFile("#{buildDirectoryPath}/src/designer/src/designer/images/designer.png","#{builtSoftwareDirectoryPath}#{rootPath}usr/share/pixmaps/designer-qt#{majorVersion}.png")
            designerData = <<-CODE
            [Desktop Entry]
            Name=Qt#{majorVersion} Designer
            GenericName=Interface Designer
            Comment=Design GUIs for Qt#{majorVersion} applications
            Exec=/usr/bin/qt#{majorVersion}/designer
            Icon=designer-qt#{majorVersion}.png
            MimeType=application/x-designer;
            Terminal=false
            Encoding=UTF-8
            Type=Application
            Categories=Qt;Development;
            CODE
            fileWriteData("#{builtSoftwareDirectoryPath}#{rootPath}usr/share/applications/designer-qt#{majorVersion}.desktop",designerData)
        else
            deleteFile("#{builtSoftwareDirectoryPath}#{rootPath}/usr/bin/qt#{majorVersion}/designer")
        end
        if option("Linguist")
            copyFile("#{buildDirectoryPath}/src/linguist/linguist/images/icons/linguist-128-32.png","#{builtSoftwareDirectoryPath}#{rootPath}usr/share/pixmaps/linguist-qt#{majorVersion}.png")
            linguistData = <<-CODE
            [Desktop Entry]
            Name=Qt#{majorVersion} Linguist
            Comment=Add translations to Qt#{majorVersion} applications
            Exec=/usr/bin/qt#{majorVersion}/linguist
            Icon=linguist-qt#{majorVersion}.png
            MimeType=text/vnd.trolltech.linguist;application/x-linguist;
            Terminal=false
            Encoding=UTF-8
            Type=Application
            Categories=Qt;Development;
            CODE
            fileWriteData("#{builtSoftwareDirectoryPath}#{rootPath}usr/share/applications/linguist-qt#{majorVersion}.desktop",linguistData)
        else
            deleteFile("#{builtSoftwareDirectoryPath}#{rootPath}/usr/bin/qt#{majorVersion}/linguist")
        end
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

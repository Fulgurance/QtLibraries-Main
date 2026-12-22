class Target < ISM::Software
    
    def prepare
        @buildDirectory = true
        super
    end
    
    def configure
        super

        runCmakeCommand(arguments:      "-B #{buildPath}   \
                                        -G Ninja",
                        path:           sourcePath)
    end

    def build
        super

        runCmakeCommand(arguments:      "--build #{buildPath}",
                        path:           sourcePath)
    end

    def prepareInstallation
        super

        runCmakeCommand(arguments:      "--install #{buildPath}",
                        path:           sourcePath,
                        environment:    {"DESTDIR" => "#{stagedPath}"})

        createDirectory(path: "#{stagedPath}usr/share/pixmaps")
        createDirectory(path: "#{stagedPath}usr/share/applications")

        if option(name: "Assistant")
            copyFile(   path: "#{buildPath}/src/assistant/assistant/images/assistant-128.png",
                        targetPath: "#{stagedPath}usr/share/pixmaps/assistant-qt#{majorVersion}.png")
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
            writeFile(path: "#{stagedPath}usr/share/applications/assistant-qt#{majorVersion}.desktop",data: assistantData)
        else
            deleteFile(path: "#{stagedPath}/usr/bin/qt#{majorVersion}/assistant")
        end
        if option(name: "Designer")
            copyFile(path: "#{buildPath}/src/designer/src/designer/images/designer.png",targetPath: "#{stagedPath}usr/share/pixmaps/designer-qt#{majorVersion}.png")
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
            writeFile(path: "#{stagedPath}usr/share/applications/designer-qt#{majorVersion}.desktop",data: designerData)
        else
            deleteFile(path: "#{stagedPath}/usr/bin/qt#{majorVersion}/designer")
        end
        if option(name: "Linguist")
            copyFile(path: "#{buildPath}/src/linguist/linguist/images/icons/linguist-128-32.png",targetPath: "#{stagedPath}usr/share/pixmaps/linguist-qt#{majorVersion}.png")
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
            writeFile(path: "#{stagedPath}usr/share/applications/linguist-qt#{majorVersion}.desktop",data: linguistData)
        else
            deleteFile(path: "#{stagedPath}/usr/bin/qt#{majorVersion}/linguist")
        end
        if option(name: "Qdbusviewer")
            copyFile(path: "#{buildPath}/src/qdbus/qdbusviewer/images/qdbusviewer-128.png",targetPath: "#{stagedPath}usr/share/pixmaps/qdbusviewer-qt#{majorVersion}.png")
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
            writeFile(path: "#{stagedPath}usr/share/applications/qdbusviewer-qt#{majorVersion}.desktop",data: qdbusviewerData)
        else
            deleteFile(path: "#{stagedPath}/usr/bin/qt#{majorVersion}/qdbusviewer")
        end

        createDirectory(path: "#{stagedPath}/usr/bin")

        dirContent(path: "#{stagedPath}/usr/bin/qt#{majorVersion}").each do |filePath|
            fileName = pathBasename(path: filePath)

            if fileName == "qmake#{majorVersion}" || fileName == "qtpaths#{majorVersion}"
                next
            end

            linkName = case fileName
                       when "qmake", "qtpaths"
                           "#{fileName}#{majorVersion}"
                       else
                           "#{fileName}-qt#{majorVersion}"
                       end

            createSymlink(   target: "/usr/bin/qt#{majorVersion}/#{fileName}",
                        path:   "#{stagedPath}/usr/bin/#{linkName}",
                        type:   :symbolicLink)
        end
    end

end

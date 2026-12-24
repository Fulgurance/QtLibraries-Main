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
                        targetPath: "#{stagedPath}usr/share/pixmaps/assistant-qt#{versionFamily}.png")
            assistantData = <<-CODE
            [Desktop Entry]
            Name=Qt#{versionFamily} Assistant
            Comment=Shows Qt#{versionFamily} documentation and examples
            Exec=/usr/bin/qt#{versionFamily}/assistant
            Icon=assistant-qt#{versionFamily}.png
            Terminal=false
            Encoding=UTF-8
            Type=Application
            Categories=Qt;Development;Documentation;
            CODE
            writeFile(path: "#{stagedPath}usr/share/applications/assistant-qt#{versionFamily}.desktop",data: assistantData)
        else
            deleteFile(path: "#{stagedPath}/usr/bin/qt#{versionFamily}/assistant")
        end
        if option(name: "Designer")
            copyFile(path: "#{buildPath}/src/designer/src/designer/images/designer.png",targetPath: "#{stagedPath}usr/share/pixmaps/designer-qt#{versionFamily}.png")
            designerData = <<-CODE
            [Desktop Entry]
            Name=Qt#{versionFamily} Designer
            GenericName=Interface Designer
            Comment=Design GUIs for Qt#{versionFamily} applications
            Exec=/usr/bin/qt#{versionFamily}/designer
            Icon=designer-qt#{versionFamily}.png
            MimeType=application/x-designer;
            Terminal=false
            Encoding=UTF-8
            Type=Application
            Categories=Qt;Development;
            CODE
            writeFile(path: "#{stagedPath}usr/share/applications/designer-qt#{versionFamily}.desktop",data: designerData)
        else
            deleteFile(path: "#{stagedPath}/usr/bin/qt#{versionFamily}/designer")
        end
        if option(name: "Linguist")
            copyFile(path: "#{buildPath}/src/linguist/linguist/images/icons/linguist-128-32.png",targetPath: "#{stagedPath}usr/share/pixmaps/linguist-qt#{versionFamily}.png")
            linguistData = <<-CODE
            [Desktop Entry]
            Name=Qt#{versionFamily} Linguist
            Comment=Add translations to Qt#{versionFamily} applications
            Exec=/usr/bin/qt#{versionFamily}/linguist
            Icon=linguist-qt#{versionFamily}.png
            MimeType=text/vnd.trolltech.linguist;application/x-linguist;
            Terminal=false
            Encoding=UTF-8
            Type=Application
            Categories=Qt;Development;
            CODE
            writeFile(path: "#{stagedPath}usr/share/applications/linguist-qt#{versionFamily}.desktop",data: linguistData)
        else
            deleteFile(path: "#{stagedPath}/usr/bin/qt#{versionFamily}/linguist")
        end
        if option(name: "Qdbusviewer")
            copyFile(path: "#{buildPath}/src/qdbus/qdbusviewer/images/qdbusviewer-128.png",targetPath: "#{stagedPath}usr/share/pixmaps/qdbusviewer-qt#{versionFamily}.png")
            qdbusviewerData = <<-CODE
            [Desktop Entry]
            Name=Qt#{versionFamily} QDbusViewer
            GenericName=D-Bus Debugger
            Comment=Debug D-Bus applications
            Exec=/usr/bin/qt#{versionFamily}/qdbusviewer
            Icon=qdbusviewer-qt#{versionFamily}.png
            Terminal=false
            Encoding=UTF-8
            Type=Application
            Categories=Qt;Development;Debugger;
            CODE
            writeFile(path: "#{stagedPath}usr/share/applications/qdbusviewer-qt#{versionFamily}.desktop",data: qdbusviewerData)
        else
            deleteFile(path: "#{stagedPath}/usr/bin/qt#{versionFamily}/qdbusviewer")
        end

        createDirectory(path: "#{stagedPath}/usr/bin")

        dirContent(path: "#{stagedPath}/usr/bin/qt#{versionFamily}").each do |filePath|
            fileName = pathBasename(path: filePath)

            if fileName == "qmake#{versionFamily}" || fileName == "qtpaths#{versionFamily}"
                next
            end

            linkName = case fileName
                       when "qmake", "qtpaths"
                           "#{fileName}#{versionFamily}"
                       else
                           "#{fileName}-qt#{versionFamily}"
                       end

            createSymlink(   target: "/usr/bin/qt#{versionFamily}/#{fileName}",
                        path:   "#{stagedPath}/usr/bin/#{linkName}",
                        type:   :symbolicLink)
        end
    end

end

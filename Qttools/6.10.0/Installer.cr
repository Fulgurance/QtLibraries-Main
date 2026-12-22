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

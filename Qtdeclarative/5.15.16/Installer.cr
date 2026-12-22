class Target < ISM::Software

    def prepare
        @buildDirectory = true
        super
    end
    
    def configure
        super

        runQmakeCommand(arguments:  "..",
                        path:       buildPath)
    end
    
    def build
        super

        runMakeCommand(path: buildPath)
    end
    
    def prepareInstallation
        super

        runMakeCommand( arguments:  "INSTALL_ROOT=#{stagedPath} install",
                    path:       buildPath)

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

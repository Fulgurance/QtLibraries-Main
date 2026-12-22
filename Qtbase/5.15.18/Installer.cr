class Target < ISM::Software
    
    def configure
        super

        runConfigureCommand(arguments:  "--prefix=/usr                                              \
                                    --archdatadir=/usr/lib/qt#{majorVersion}                    \
                                    --bindir=/usr/bin/qt#{majorVersion}                         \
                                    --plugindir=/usr/lib/qt#{majorVersion}/plugins              \
                                    --qmldir=/usr/lib/qt#{majorVersion}/qml                     \
                                    --libexecdir=/usr/lib/qt#{majorVersion}/libexec             \
                                    --importdir=/usr/lib/qt#{majorVersion}/imports              \
                                    --headerdir=/usr/include/qt#{majorVersion}                  \
                                    --datadir=/usr/share/qt#{majorVersion}                      \
                                    --docdir=/usr/share/doc/qt#{majorVersion}                   \
                                    --translationdir=/usr/share/qt#{majorVersion}/translations  \
                                    --sysconfdir=/etc/xdg                           \
                                    --confirm-license                               \
                                    --opensource                                    \
                                    #{option(name: "Dbus") ? "--dbus-linked" : ""}        \
                                    #{option(name: "Openssl") ? "--openssl-linked" : ""}  \
                                    #{option(name: "Harfbuzz") ? "-system-harfbuzz" : ""} \
                                    #{option(name: "Sqlite") ? "-system-sqlite" : ""}     \
                                    #{option(name: "Xcb") ? "-xcb" : ""}                  \
                                    #{option(name: "Cups") ? "-cups" : ""}                \
                                    --nomake=examples                               \
                                    --no-rpath                                      \
                                    --syslog",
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

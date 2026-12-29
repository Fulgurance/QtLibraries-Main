class Target < ISM::Software
    
    def configure
        super

        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr                                              \
                                 --archdatadir=/usr/lib/qt#{versionFamily}                    \
                                 --bindir=/usr/bin/qt#{versionFamily}                         \
                                 --plugindir=/usr/lib/qt#{versionFamily}/plugins              \
                                 --qmldir=/usr/lib/qt#{versionFamily}/qml                     \
                                 --libexecdir=/usr/lib/qt#{versionFamily}/libexec             \
                                 --importdir=/usr/lib/qt#{versionFamily}/imports              \
                                 --headerdir=/usr/include/qt#{versionFamily}                  \
                                 --datadir=/usr/share/qt#{versionFamily}                      \
                                 --docdir=/usr/share/doc/qt#{versionFamily}                   \
                                 --translationdir=/usr/share/qt#{versionFamily}/translations  \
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
                     path: inSourceBuildPath)
    end
    
    def build
        super

        runMakeCommand(path: inSourceBuildPath)
    end
    
    def prepareInstallation
        super

        runMakeCommand( arguments:  "INSTALL_ROOT=#{stagedPath} install",
                    path:       inSourceBuildPath)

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

class Target < ISM::Software

    def prepare
        @buildDirectory = true
        super
    end

    def configure
        super

        runCmakeCommand(arguments:      "-B #{buildPath}                                           \
                                        -G Ninja                                                            \
                                        -DCMAKE_INSTALL_PREFIX=/usr                                         \
                                        -DINSTALL_ARCHDATADIR=/usr/lib/qt#{majorVersion}                    \
                                        -DINSTALL_BINDIR=/usr/bin/qt#{majorVersion}                         \
                                        -DINSTALL_PLUGINSDIR=/usr/lib/qt#{majorVersion}/plugins             \
                                        -DINSTALL_QMLDIR=/usr/lib/qt#{majorVersion}/qml                     \
                                        -DINSTALL_LIBEXECDIR=/usr/lib/qt#{majorVersion}/libexec             \
                                        -DINSTALL_INCLUDEDIR=/usr/include/qt#{majorVersion}                 \
                                        -DINSTALL_DATADIR=/usr/share/qt#{majorVersion}                      \
                                        -DINSTALL_DOCDIR=/usr/share/doc/qt#{majorVersion}                   \
                                        -DINSTALL_TRANSLATIONSDIR=/usr/share/qt#{majorVersion}/translations \
                                        -DINSTALL_SYSCONFDIR=/etc/xdg                                       \
                                        -DQT_UNITY_BUILD=ON                                                 \
                                        -DQT_FEATURE_relocatable=OFF                                        \
                                        -DQT_FEATURE_androiddeployqt=OFF                                    \
                                        -DQT_BUILD_TESTS_BY_DEFAULT=OFF                                     \
                                        -DQT_BUILD_EXAMPLES=OFF                                             \
                                        -DFEATURE_rpath=OFF                                                 \
                                        -DFEATURE_dbus=#{option(name: "Dbus") ? "ON" : "OFF"}                     \
                                        -DFEATURE_dbus_linked=#{option(name: "Dbus") ? "ON" : "OFF"}              \
                                        -DFEATURE_openssl=#{option(name: "Openssl") ? "ON" : "OFF"}               \
                                        -DFEATURE_openssl_linked=#{option(name: "Openssl") ? "ON" : "OFF"}        \
                                        -DFEATURE_system_freetype=ON                                        \
                                        -DFEATURE_harfbuzz=#{option(name: "Harfbuzz") ? "ON" : "OFF"}             \
                                        -DFEATURE_system_harfbuzz=#{option(name: "Harfbuzz") ? "ON" : "OFF"}      \
                                        -DFEATURE_sql_sqlite=#{option(name: "Sqlite") ? "ON" : "OFF"}             \
                                        -DFEATURE_system_sqlite=#{option(name: "Sqlite") ? "ON" : "OFF"}          \
                                        -DFEATURE_xcb=#{option(name: "Xcb") ? "ON" : "OFF"}                       \
                                        -DFEATURE_cups=#{option(name: "Cups") ? "ON" : "OFF"}                     \
                                        -DFEATURE_system_zlib=ON                                            \
                                        -DFEATURE_system_pcre2=#{option(name: "Pcre2") ? "ON" : "OFF"}",
                        path:           sourcePath,)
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

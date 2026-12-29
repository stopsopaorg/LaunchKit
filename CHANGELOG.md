# Changelog

## [0.6.0](https://github.com/stopsopaorg/LaunchKit/compare/v0.5.0...v0.6.0) (2026-12-29)


### Features

* **app:** bounce the Dock icon while a flagged service is running ([19baac0](https://github.com/stopsopaorg/LaunchKit/commit/19baac0477fa933b508406078614707d784c4520))

## [0.5.0](https://github.com/stopsopaorg/LaunchKit/compare/v0.4.0...v0.5.0) (2026-12-29)


### Features

* **app:** ask for the administrator password once per app session ([048e9a7](https://github.com/stopsopaorg/LaunchKit/commit/048e9a79478988b7e1f5e5df7ca51fec2a89d612))
* **app:** reset the Touch ID offer in Settings ([048f7a3](https://github.com/stopsopaorg/LaunchKit/commit/048f7a3d72caa424fc6de0613218f8a5875c8d48))
* **app:** unlock the administrator password with Touch ID ([0c0c87f](https://github.com/stopsopaorg/LaunchKit/commit/0c0c87f0adb57e399b082abdbe8a6b09e011754a))

## [0.4.0](https://github.com/stopsopaorg/LaunchKit/compare/v0.3.0...v0.4.0) (2026-12-28)


### Features

* **app:** show the description of a service in a tab of the detail view ([5dd8c61](https://github.com/stopsopaorg/LaunchKit/commit/5dd8c61d00387c3951461fc9f25452b2846a00fb))


### Bug Fixes

* **start:** report a script which stays up as running after 5 s instead of waiting 60 s ([cb69afa](https://github.com/stopsopaorg/LaunchKit/commit/cb69afac1bd22245207e79ef447a1872453fcde7))

## [0.3.0](https://github.com/stopsopaorg/LaunchKit/compare/v0.2.1...v0.3.0) (2026-12-28)


### Features

* **xx:** add ghrunner command for the self-hosted GitHub Actions runner ([6cd6ccc](https://github.com/stopsopaorg/LaunchKit/commit/6cd6ccc13e3705645209d7f7e33b5f64f56eb692))


### Bug Fixes

* **checks:** skip root safety for a system daemon which runs as another user ([0dbc797](https://github.com/stopsopaorg/LaunchKit/commit/0dbc7975cb33009ba5dce756974847ddb4fc623b))

## [0.2.1](https://github.com/stopsopa/LaunchKit/compare/v0.2.0...v0.2.1) (2026-12-23)


### Bug Fixes

* **app:** make the app compile with the swift of the release pipeline ([c8a0375](https://github.com/stopsopa/LaunchKit/commit/c8a03758a630a8bcdfca48b4b738724234ec46c1))

## [0.2.0](https://github.com/stopsopa/LaunchKit/compare/v0.1.0...v0.2.0) (2026-12-23)


### Features

* **app:** add and edit services in a validated form instead of raw yaml ([88d537b](https://github.com/stopsopa/LaunchKit/commit/88d537be6739ac7571ae2caf927099bbc22f860d))
* **app:** add app icon, a rocket launching from a laptop ([126eeb3](https://github.com/stopsopa/LaunchKit/commit/126eeb3cf2b8c3e3412771c09e38a3451600be7e))
* **app:** add clear and copy to the log view, copy all paths to the files list ([a16b661](https://github.com/stopsopa/LaunchKit/commit/a16b661221f896dd55f88237019b4a6402cc38cd))
* **app:** add settings with the global open command, expand ~/ inside open commands ([a732f74](https://github.com/stopsopa/LaunchKit/commit/a732f7406a354109999e2c1642ef3f524f8ef182))
* **app:** button "Copy" in the list of files of a service ([b37842e](https://github.com/stopsopa/LaunchKit/commit/b37842efc196f910660c7a6ce1d50bdbf73512f9))
* **app:** confirm copying a file path with a "Copied" bubble above the button ([439cfad](https://github.com/stopsopa/LaunchKit/commit/439cfad0d777f33b0b34f21c1bf917354d5b2186))
* **app:** copy the whole content of any detail tab as text, checks included ([081ece0](https://github.com/stopsopa/LaunchKit/commit/081ece0848019c13e5e3825f0b99e09287a9f251))
* **app:** edit environment variables as rows with add and remove, set PATH from the shell ([b150e1d](https://github.com/stopsopa/LaunchKit/commit/b150e1d7e62a1ed135cd7a85696677d4b906c9bc))
* **app:** explain every control in its tooltip: what it is, what it does, when to use it ([c70ad44](https://github.com/stopsopa/LaunchKit/commit/c70ad444431f8bad9ec27d46eb955b13e00af3f8))
* **app:** go back to the drawn rocket on a night-sky tile as the app icon ([8e9c0ba](https://github.com/stopsopa/LaunchKit/commit/8e9c0ba8be159e2b5565020b0bf80cdee32a5d4e))
* **app:** remember the window size and position, the height of the detail pane and its tab ([0684ab8](https://github.com/stopsopa/LaunchKit/commit/0684ab81ef8ccdd5c9074c9ad325d5996e1d2600))
* **app:** remove the global open command, settings and the open config button ([35c1493](https://github.com/stopsopa/LaunchKit/commit/35c14935f016c040fdfd59cf37d2e75e1c9b7a24))
* **app:** run the health check command from the form and show its result ([49b7463](https://github.com/stopsopa/LaunchKit/commit/49b746312d376574c82dc811910aa7254223e6a2))


### Bug Fixes

* **app:** explain why a service could not be loaded instead of pointing to Login Items ([753120a](https://github.com/stopsopa/LaunchKit/commit/753120aad9ae0146981e711cb61d4dd8e339d733))
* **app:** show a health check as a setting of its service, not as another row ([809d995](https://github.com/stopsopa/LaunchKit/commit/809d995314bdba367ff773d523b8512a9817f35b))
* **app:** stop reporting a health check as outdated after every sync ([bf4a922](https://github.com/stopsopa/LaunchKit/commit/bf4a9221e38f5381f160e52c49a9262690ddb8cc))

## 0.1.0 (2026-12-22)


### Features

* **server:** keep servers running with restart policy, health checks and start, stop, restart ([660497e](https://github.com/stopsopa/LaunchKit/commit/660497ee9d6dde14f07e7bd03d057c9a4b32caec))

<!--
SPDX-FileCopyrightText: 2026 Priya Vijai Kalyan <priyavijai.kalyan2007@proton.me>
SPDX-FileCopyrightText: 2026 Outcrop Inc
SPDX-License-Identifier: GPL-3.0-or-later
Repository: rapid
File GUID: 9a3d62db-41bf-49b9-a012-643f8b078d32
Created: 2026
-->
<!-- AGENT: Public applications, installation, support, and component build instructions. -->

# Rapid

Rapid is a collection of open-source utilities from [Outcrop Inc](https://outcrop.us/).
We use coding agents to build tools for tasks we repeat, from reviewing Markdown specs to preparing photos for print.
Both apps work without an account and process your files on your device.

## <img src="src/monoleaf/apple/Mac/Assets.xcassets/AppIcon.appiconset/AppIcon-512.png" width="40" alt=""> Monoleaf

Open a folder of Markdown files and follow references between documents and sections.
Monoleaf renders diagrams, equations, tables, and code. Highlight a passage, add a comment, or keep notes as you read.
Your notes stay separate from the Markdown until you export them. On Mac, you can write them back to the file.

Get Monoleaf on the App Store for
[Mac](https://apps.apple.com/us/app/monoleaf/id6837811940?platform=mac),
[iPhone](https://apps.apple.com/us/app/monoleaf/id6837811940?platform=iphone), or
[iPad](https://apps.apple.com/us/app/monoleaf/id6837811940?platform=ipad).

[User guide](https://outcrop.us/apps/monoleaf/) · [Source](src/monoleaf/) · [Developer guide](src/monoleaf/README.md)

## <img src="src/cropprint/CropPrint/Assets.xcassets/AppIcon.appiconset/AppIcon-512.png" width="40" alt=""> CropPrint

Choose a print, passport, or screen size and move the crop frame over your photo.
CropPrint saves a copy without stretching the image or changing the original.
You can also arrange several copies on one sheet for printing.

Get CropPrint on the App Store for [iPhone and iPad](https://apps.apple.com/us/app/cropprint/id6808373041).

[User guide](https://outcrop.us/apps/cropprint/) · [Source](src/cropprint/) · [Developer guide](src/cropprint/README.md)

## Privacy and support

Neither app collects telemetry. Monoleaf can download Markdown and images from their hosts.
You can disable remote loading or use cached content offline. CropPrint can download optional fonts and frames.
The [privacy policy](https://outcrop.us/privacy/) explains these requests and the website's use of analytics.

Visit [support](https://outcrop.us/support/) for help.
Use [GitHub Issues](https://github.com/priyavijaikalyan2007/rapid/issues) to report bugs or request features.
Report vulnerabilities [privately](SECURITY.md).

## Build from source

Install Xcode and the required platform SDKs on your Mac. The test scripts also require Python 3.10 or later.
Monoleaf builds use Apple silicon, Node.js, and npm. Run commands from the repository root.

For Monoleaf, install the renderer dependencies before the first build.

```sh
npm ci --prefix src/monoleaf/renderer --ignore-scripts
```

| Task | Monoleaf | CropPrint |
| --- | --- | --- |
| Run tests | `./test.sh monoleaf` | `./test.sh cropprint` |
| Build for Mac | `./src/monoleaf/build.sh macos` | `./src/cropprint/build.sh macos` |
| Build for iPhone and iPad | `./src/monoleaf/build.sh ios` | `./src/cropprint/build.sh ios` |

See [project setup](PROJECT.md#development-prerequisites) for repository-wide prerequisites and commands.
Outcrop maintains the catalog, guides and support pages in a separate [website repository](https://github.com/priyavijaikalyan2007/website).

## License and contributions

Project code and documentation use [GPL-3.0-or-later](LICENSE).
[Third-party materials](THIRD_PARTY_NOTICES.md) retain their own licenses.
Only maintainers can contribute code or documentation. See the [contribution guide](CONTRIBUTING.md).

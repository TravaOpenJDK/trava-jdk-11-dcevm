Trava-jdk-11-dcevm
==================
<p align="left">
    <a href="https://github.com/TravaOpenJDK/trava-jdk-11-dcevm/actions/workflows/build.yml">
        <img src="https://github.com/TravaOpenJDK/trava-jdk-11-dcevm/actions/workflows/build.yml/badge.svg?branch=master" alt="Build Status">
    </a>
    <a href="https://www.apache.org/licenses/LICENSE-2.0.html">
        <img src="https://img.shields.io/:license-apache-blue.svg" alt="License">
    </a>
    <a href="https://gitter.im/HotswapProjects/user">
        <img src="https://badges.gitter.im/Join%20Chat.svg" alt="Gitter">
    </a>
    <a href="https://twitter.com/intent/follow?screen_name=HSwapAgent">
        <img src="https://img.shields.io/twitter/follow/HSwapAgent.svg?style=social&logo=twitter" alt="follow on Twitter">
    </a>
</p>

TravaOpenJDK11 is OpenJDK11 for developers. Since it is based on **dcevm** and integrated **HotswapAgent**, it allows **advanced hotswap** like method-field addition and many more. Trava is a build farm created and maintained by [HotswapProjects](https://github.com/HotswapProjects). The build is as transparent as possible: the [dcevm-11 source code](https://github.com/TravaOpenJDK/trava-jdk11u-dcevm) is built on GitHub Actions with the standard OpenJDK build (`configure` and `make`), and the produced JDK image is bundled with [HotswapAgent](https://github.com/HotswapProjects/HotswapAgent).

## Install
Download a binary from the [releases](https://github.com/TravaOpenJDK/trava-jdk-11-dcevm/releases), unpack it and set `JAVA_HOME` to its location (or add it as a JDK to your IDE). Then [check the distribution](#check-distribution).

The current build produces **Linux x64** binaries only and needs glibc 2.28 or newer. The last release with **Windows** and **macOS** binaries is [11.0.15](https://github.com/TravaOpenJDK/trava-jdk-11-dcevm/releases/tag/dcevm-11.0.15%2B1).

## News since dcevm-11.0.9

### New JVM option -XX:HotswapAgent
Starting with dcevm-11.0.9 HotswapAgent is disabled by default. HotswapAgent support can now be enabled in 3 different modes:
- `-XX:HotswapAgent=fatjar` turns on internal fatjar HotswapAgent
- `-XX:HotswapAgent=core` turns on internal core HotswapAgent
- `-XX:HotswapAgent=external` sets up HotswapAgent support in the JVM and leaves the configuration of an external HotswapAgent to the user. The user must supply hotswap-agent.jar using an additional argument, e.g. `-javaagent:<path>/hotswap-agent.jar`

The default value is `disabled`.

`HotswapAgent=core` mode has no plugins except the core JVM plugins. It is faster, since it needs less scanning and less class copying. Additional plugins must be configured as maven dependencies in `pom.xml`. In `HotswapAgent=fatjar` mode all plugins are available from the start, which slows down application startup a little.

### G1 garbage collector is default
Since dcevm-11.0.9 G1 is the default garbage collector, which improves compatibility with the standard JDK. It is the first necessary step towards replacing the system JDK with dcevm in the future. Serial GC can be turned on with the standard option `-XX:+UseSerialGC`.

## Configure
For HotswapAgent configuration see [hotswapagent.org](https://hotswapagent.org/). HotswapAgent support can be turned on using the option `-XX:HotswapAgent=[fatjar,core,external]`.

## Additional Info

### Changes in dcevm11
Starting with dcevm11 option **-XXaltjvm=dcevm** is no longer supported. There is a full java-11-openjdk distribution instead of it.

### Content
* `Openjdk11u-dcevm-linux-x64.tar.gz` - **Linux** x64 JDK bundled with HotswapAgent
* `Openjdk11u-dcevm-windows-x64.zip` - **Windows** x64 JDK bundled with HotswapAgent (up to 11.0.15)
* `Openjdk11u-dcevm-mac-x64.tar.gz` - **macOS** x64 JDK bundled with HotswapAgent (up to 11.0.15)

## HOWTO

### Fallback to standard redefinition
Use the option `-XX:-AllowEnhancedClassRedefinition` to disable advanced redefinition and switch the JVM to standard redefinition (only in-method modifications are allowed).

* Enabling HotswapAgent with `-XX:HotswapAgent` always turns advanced redefinition on, even if this option is used.
* Flight Recorder turns advanced redefinition off, unless HotswapAgent is enabled.

### Check distribution
```
hotswap@skybber ~ $ java -XX:HotswapAgent=fatjar -version
Starting HotswapAgent '/usr/lib/jvm/java-11-openjdk/lib/hotswap/hotswap-agent.jar'
HOTSWAP AGENT: 18:06:22.007 INFO (org.hotswap.agent.HotswapAgent) - Loading Hotswap agent {1.4.2-SNAPSHOT} - unlimited runtime class redefinition.
HOTSWAP AGENT: 18:06:22.221 INFO (org.hotswap.agent.config.PluginRegistry) - Discovered plugins: [Hotswapper, WatchResources, AnonymousClassPatch, ClassInitPlugin, JdkPlugin, Hibernate, Hibernate3JPA, Hibernate3, Spring, Jersey1, Jersey2, Jetty, Tomcat, ZK, Logback, Log4j2, MyFaces, Mojarra, Omnifaces, ELResolver, WildFlyELResolver, OsgiEquinox, Owb, Proxy, WebObjects, Weld, JBossModules, ResteasyRegistry, Deltaspike, GlassFish, Vaadin, Wicket, CxfJAXRS, FreeMarker, Undertow, MyBatis]
openjdk version "11.0.9" 2020-10-20
OpenJDK Runtime Environment (build 11.0.9+0)
```
With HotswapAgent disabled:

```
hotswap@skybber ~ $ java -version
openjdk version "11.0.9" 2020-10-20
OpenJDK Runtime Environment (build 11.0.9+0)
Dynamic Code Evolution 64-Bit Server VM (build 11.0.9+0, mixed mode)
```

## Build your own binaries
You do not have to use the supplied binaries, you can build your own in several clicks:

* Fork this repository
* Go to Actions and run the **Build DCEVM JDK** workflow manually
* Download the `Openjdk11u-dcevm-linux-x64` artifact from the finished run

The workflow has these inputs:

| Input | Description | Default |
|---|---|---|
| `source_repo` | Repository with the JDK sources | `TravaOpenJDK/trava-jdk11u-dcevm` |
| `source_ref` | Branch, tag or commit to build | `dcevm11-jdk-11.0.33.1` |
| `version_build` | Build number (the part after `+`) | `1` |
| `hotswap_agent_version` | HotswapAgent version on Maven Central | `2.0.5` |

The workflow also runs on every pull request, with the default values.

### Build locally
On AlmaLinux 8 you can run the same steps as the workflow:
```
# as root
scripts/install-deps-el8.sh

git clone --depth 1 --branch dcevm11-jdk-11.0.33.1 https://github.com/TravaOpenJDK/trava-jdk11u-dcevm.git jdk-source
export BOOT_JDK=/usr/lib/jvm/java-11-openjdk
export CACERTS_FILE=/etc/pki/java/cacerts
scripts/build.sh jdk-source dist
scripts/smoke-test.sh dist/dcevm-*/
```
Optional variables are described in [scripts/build.sh](scripts/build.sh).

## HOWTO deploy a new release
The workflow does not create releases, and pushing a tag does not start a build. Publish a release manually:

1. To build a new JDK version, update the `source_ref` default in `.github/workflows/build.yml`. It is there twice: in the inputs and in the checkout step.
2. Run the **Build DCEVM JDK** workflow on `master` and wait until the build and the smoke tests pass.
3. Download the artifact of that run and unpack it. It contains the `.tar.gz` package and its `.sha256` checksum.
4. [Create a release](https://github.com/TravaOpenJDK/trava-jdk-11-dcevm/releases/new) with a new tag `dcevm-<version>+<build>` (e.g. `dcevm-11.0.33.1+1`) on the commit that was built, and attach both files.

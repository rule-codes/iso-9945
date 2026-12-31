# iso-9945

An independent implementation of ISO 9945. Not affiliated with, endorsed by or certified by ISO.

Use this package when you need to make POSIX system calls from Swift on macOS or Linux with typed errors and owned descriptors: files, directories, locks, pipes, sockets, memory maps, signals, processes, threads, clocks and the environment.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/iso-9945", branch: "main")`
- `.product(name: "ISO 9945", package: "iso-9945")`
- `.product(name: "ISO 9945 Kernel File", package: "iso-9945")`, which needs `traits: ["File"]` on the `.package` line
- `.product(name: "ISO 9945 Kernel Directory", package: "iso-9945")`, which needs `traits: ["Directory"]` on the `.package` line
- `.product(name: "ISO 9945 Kernel Lock", package: "iso-9945")`, which needs `traits: ["Lock"]` on the `.package` line
- `.product(name: "ISO 9945 Kernel Socket Address", package: "iso-9945")`
- `.product(name: "ISO 9945 Kernel Socket", package: "iso-9945")`, which needs `traits: ["Socket"]` on the `.package` line
- `.product(name: "ISO 9945 Kernel Memory", package: "iso-9945")`
- `.product(name: "ISO 9945 Kernel Signal", package: "iso-9945")`
- `.product(name: "ISO 9945 Kernel Process", package: "iso-9945")`
- `.product(name: "ISO 9945 Kernel Thread", package: "iso-9945")`
- `.product(name: "ISO 9945 Kernel Terminal", package: "iso-9945")`, which needs `traits: ["Terminal"]` on the `.package` line
- `.product(name: "ISO 9945 Kernel Environment", package: "iso-9945")`, which needs `traits: ["Environment"]` on the `.package` line
- `.product(name: "ISO 9945 Kernel Clock", package: "iso-9945")`, which needs `traits: ["Clock"]` on the `.package` line
- `.product(name: "ISO 9945 Kernel Time", package: "iso-9945")`
- `.product(name: "ISO 9945 Kernel System", package: "iso-9945")`
- `.product(name: "ISO 9945 C Library", package: "iso-9945")`
- `.product(name: "ISO 9945 Kernel Identity", package: "iso-9945")`
- `.product(name: "ISO 9945 Kernel Poll", package: "iso-9945")`
- `.product(name: "ISO 9945 Glob", package: "iso-9945")`
- `.product(name: "ISO 9945 Loader", package: "iso-9945")`, which needs `traits: ["Loader"]` on the `.package` line
- `.product(name: "ISO 9945 Utility", package: "iso-9945")`
- `.product(name: "ISO 9945 Kernel Test Support", package: "iso-9945")`
- `.product(name: "ISO 9945 Utility Coder", package: "iso-9945")`, which needs `traits: ["Coder"]` on the `.package` line
- `.product(name: "ISO 9945 Shell Command Language", package: "iso-9945")`, which needs `traits: ["ShellCommandLanguage"]` on the `.package` line
- `.product(name: "ISO 9945 Utility Write", package: "iso-9945")`
- `.product(name: "ISO 9945 Utility Syntax", package: "iso-9945")`, which needs `traits: ["UtilitySyntax"]` on the `.package` line
- `.product(name: "ISO 9945 Utility Syntax Test Support", package: "iso-9945")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Path` here has the same name as the one of mxcl/path.swift; to use both, write:

`.product(name: "Path", package: "path.swift", moduleAliases: ["Path": "MXPath"])`

Module `Path` here has the same name as the one of mxcl/swift-sh, and no alias is known to build both into one app.

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `ISO 9945` (library)
- `ISO 9945 Kernel File` (library)
- `ISO 9945 Kernel Directory` (library)
- `ISO 9945 Kernel Lock` (library)
- `ISO 9945 Kernel Socket Address` (library)
- `ISO 9945 Kernel Socket` (library)
- `ISO 9945 Kernel Memory` (library)
- `ISO 9945 Kernel Signal` (library)
- `ISO 9945 Kernel Process` (library)
- `ISO 9945 Kernel Thread` (library)
- `ISO 9945 Kernel Terminal` (library)
- `ISO 9945 Kernel Environment` (library)
- `ISO 9945 Kernel Clock` (library)
- `ISO 9945 Kernel Time` (library)
- `ISO 9945 Kernel System` (library)
- `ISO 9945 C Library` (library)
- `ISO 9945 Kernel Identity` (library)
- `ISO 9945 Kernel Poll` (library)
- `ISO 9945 Glob` (library)
- `ISO 9945 Loader` (library)
- `ISO 9945 Utility` (library)
- `ISO 9945 Kernel Test Support` (library)
- `ISO 9945 Utility Coder` (library)
- `ISO 9945 Shell Command Language` (library)
- `ISO 9945 Utility Write` (library)
- `ISO 9945 Utility Syntax` (library)
- `ISO 9945 Utility Syntax Test Support` (library)

## Traits

- `Coder`
- `Loader`
- `File`
- `Socket`
- `Directory`
- `Environment`
- `Lock`
- `Clock`
- `Terminal`
- `ShellCommandLanguage`
- `UtilitySyntax`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### ISO_9945

- `ISO.9945` (enum)
- `ISO.9945.Kernel` (enum)
- `ISO.9945.Kernel.Close` (enum)
- `ISO.9945.Kernel.Close.Error` (enum)
- `ISO.9945.Kernel.Copy` (enum)
- `ISO.9945.Kernel.Copy.Error` (enum)
- `ISO.9945.Kernel.Descriptor` (struct)
- `ISO.9945.Kernel.Descriptor.Duplicate` (enum)
- `ISO.9945.Kernel.Descriptor.Duplicate.Error` (enum)
- `ISO.9945.Kernel.Descriptor.Validity` (enum)
- `ISO.9945.Kernel.Descriptor.Validity.Error` (enum)
- `ISO.9945.Kernel.Descriptor.Validity.Error.Limit` (enum)
- `ISO.9945.Kernel.Device` (struct)
- `ISO.9945.Kernel.Directory` (enum)
- `ISO.9945.Kernel.Directory.Create` (enum)
- `ISO.9945.Kernel.Directory.Create.Error` (enum)
- `ISO.9945.Kernel.Directory.Entry` (struct)
- `ISO.9945.Kernel.Directory.Error` (enum)
- `ISO.9945.Kernel.Directory.Remove` (enum)
- `ISO.9945.Kernel.Directory.Remove.Error` (enum)
- `ISO.9945.Kernel.Directory.Working` (enum)
- `ISO.9945.Kernel.Directory.Working.Error` (enum)
- `ISO.9945.Kernel.File` (enum)
- `ISO.9945.Kernel.File.Attributes` (enum)
- `ISO.9945.Kernel.File.Attributes.Error` (enum)
- `ISO.9945.Kernel.File.Attributes.Error.IO` (enum)
- `ISO.9945.Kernel.File.Attributes.Error.Path` (enum)
- `ISO.9945.Kernel.File.Attributes.Error.Permission` (enum)
- `ISO.9945.Kernel.File.Chown` (enum)
- `ISO.9945.Kernel.File.Chown.Error` (enum)
- `ISO.9945.Kernel.File.Chown.Error.IO` (enum)
- `ISO.9945.Kernel.File.Chown.Error.Path` (enum)
- `ISO.9945.Kernel.File.Chown.Error.Permission` (enum)
- `ISO.9945.Kernel.File.Control` (enum)
- `ISO.9945.Kernel.File.Control.Error` (enum)
- `ISO.9945.Kernel.File.Delete` (enum)
- `ISO.9945.Kernel.File.Delete.Error` (enum)
- `ISO.9945.Kernel.File.Delta` (typealias)
- `ISO.9945.Kernel.File.Flush` (enum)
- `ISO.9945.Kernel.File.Flush.Error` (enum)
- `ISO.9945.Kernel.File.Handle` (struct)
- `ISO.9945.Kernel.File.Handle.Error` (enum)
- `ISO.9945.Kernel.File.Handle.Operation` (enum)
- `ISO.9945.Kernel.File.Move` (enum)
- `ISO.9945.Kernel.File.Move.Error` (enum)
- `ISO.9945.Kernel.File.Offset` (typealias)
- `ISO.9945.Kernel.File.Open` (struct)
- `ISO.9945.Kernel.File.Open.Access` (enum)
- `ISO.9945.Kernel.File.Open.Blocking` (enum)
- `ISO.9945.Kernel.File.Open.Cache` (enum)
- `ISO.9945.Kernel.File.Open.Error` (enum)
- `ISO.9945.Kernel.File.Open.Exec` (enum)
- `ISO.9945.Kernel.File.Open.Exec.Close` (enum)
- `ISO.9945.Kernel.File.Open.Options` (struct)
- `ISO.9945.Kernel.File.Open.Underlying` (typealias)
- `ISO.9945.Kernel.File.Permissions` (struct)
- `ISO.9945.Kernel.File.Rename` (enum)
- `ISO.9945.Kernel.File.Rename.Error` (enum)
- `ISO.9945.Kernel.File.Seek` (enum)
- `ISO.9945.Kernel.File.Seek.Error` (enum)
- `ISO.9945.Kernel.File.Seek.Whence` (struct)
- `ISO.9945.Kernel.File.Size` (typealias)
- `ISO.9945.Kernel.File.Space` (enum)
- `ISO.9945.Kernel.File.Stats` (struct)
- `ISO.9945.Kernel.File.Stats.Error` (enum)
- `ISO.9945.Kernel.File.Stats.Kind` (enum)
- `ISO.9945.Kernel.File.Stats.Kind.Device` (enum)
- `ISO.9945.Kernel.File.Stats.Kind.Link` (enum)
- `ISO.9945.Kernel.File.Stats.Underlying` (typealias)
- `ISO.9945.Kernel.File.System` (enum)
- `ISO.9945.Kernel.File.System.Block` (enum)
- `ISO.9945.Kernel.File.System.Block.Count` (typealias)
- `ISO.9945.Kernel.File.System.Block.Size` (typealias)
- `ISO.9945.Kernel.File.System.File` (enum)
- `ISO.9945.Kernel.File.System.File.Count` (typealias)
- `ISO.9945.Kernel.File.System.ID` (typealias)
- `ISO.9945.Kernel.File.System.Kind` (struct)
- `ISO.9945.Kernel.File.System.Name` (enum)
- `ISO.9945.Kernel.File.System.Name.Length` (typealias)
- `ISO.9945.Kernel.File.System.Options` (struct)
- `ISO.9945.Kernel.File.System.Stats` (struct)
- `ISO.9945.Kernel.File.System.Stats.Error` (enum)
- `ISO.9945.Kernel.File.Times` (enum)
- `ISO.9945.Kernel.File.Times.Error` (enum)
- `ISO.9945.Kernel.File.Times.Error.IO` (enum)
- `ISO.9945.Kernel.File.Times.Error.Path` (enum)
- `ISO.9945.Kernel.File.Times.Error.Permission` (enum)
- `ISO.9945.Kernel.Group` (enum)
- `ISO.9945.Kernel.Group.ID` (typealias)
- `ISO.9945.Kernel.IO` (enum)
- `ISO.9945.Kernel.IO.Blocking` (enum)
- `ISO.9945.Kernel.IO.Blocking.Error` (enum)
- `ISO.9945.Kernel.IO.Error` (enum)
- `ISO.9945.Kernel.IO.Read` (enum)
- `ISO.9945.Kernel.IO.Read.Error` (enum)
- `ISO.9945.Kernel.IO.Write` (enum)
- `ISO.9945.Kernel.IO.Write.Error` (enum)
- `ISO.9945.Kernel.Inode` (struct)
- `ISO.9945.Kernel.Interrupt` (enum)
- `ISO.9945.Kernel.Link` (enum)
- `ISO.9945.Kernel.Link.Count` (typealias)
- `ISO.9945.Kernel.Link.Error` (enum)
- `ISO.9945.Kernel.Link.Symbolic` (enum)
- `ISO.9945.Kernel.Link.Symbolic.Error` (enum)
- `ISO.9945.Kernel.Lock` (enum)
- `ISO.9945.Kernel.Lock.Error` (enum)
- `ISO.9945.Kernel.Permission` (enum)
- `ISO.9945.Kernel.Permission.Error` (enum)
- `ISO.9945.Kernel.Pipe` (enum)
- `ISO.9945.Kernel.Pipe.Error` (enum)
- `ISO.9945.Kernel.Process` (enum)
- `ISO.9945.Kernel.Process.Group` (enum)
- `ISO.9945.Kernel.Process.Group.ID` (typealias)
- `ISO.9945.Kernel.Process.ID` (struct)
- `ISO.9945.Kernel.Signal` (enum)
- `ISO.9945.Kernel.Signal.Number` (struct)
- `ISO.9945.Kernel.Socket` (enum)
- `ISO.9945.Kernel.Socket.Backlog` (struct)
- `ISO.9945.Kernel.Socket.Error` (enum)
- `ISO.9945.Kernel.Socket.Message` (struct)
- `ISO.9945.Kernel.Socket.Message.Options` (struct)
- `ISO.9945.Kernel.Socket.Options` (struct)
- `ISO.9945.Kernel.Socket.Shutdown` (enum)
- `ISO.9945.Kernel.Socket.Shutdown.Error` (enum)
- `ISO.9945.Kernel.Socket.Shutdown.How` (enum)
- `ISO.9945.Kernel.Storage` (enum)
- `ISO.9945.Kernel.Storage.Error` (enum)
- `ISO.9945.Kernel.Syscall` (enum)
- `ISO.9945.Kernel.Syscall.Rule` (struct)
- `ISO.9945.Kernel.User` (enum)
- `ISO.9945.Kernel.User.ID` (typealias)
- `Interrupt` (typealias)
- `Syscall` (typealias)

### ISO_9945_Glob

- `ISO.9945.Glob` (enum)
- `ISO.9945.Glob.Expand` (enum)
- `ISO.9945.Glob.Expand.Error` (enum)
- `ISO.9945.Glob.Expand.Options` (struct)
- `ISO.9945.Glob.Fnmatch` (enum)
- `ISO.9945.Glob.Fnmatch.Error` (enum)
- `ISO.9945.Glob.Fnmatch.Options` (struct)

### ISO_9945_Kernel_Directory

- `ISO.9945.Kernel.Directory.Stream` (class)

### ISO_9945_Kernel_Environment

- `ISO.9945.Kernel.Environment` (enum)
- `ISO.9945.Kernel.Environment.Entries` (struct)
- `ISO.9945.Kernel.Environment.Entry` (struct)
- `ISO.9945.Kernel.Environment.Error` (enum)
- `ISO.9945.Kernel.Environment.Error.Invalid` (enum)
- `ISO.9945.Kernel.Environment.Existing` (enum)

### ISO_9945_Kernel_File

- `ISO.9945.Components` (struct)
- `ISO.9945.Filename` (struct)
- `ISO.9945.Filename.Error` (enum)
- `ISO.9945.Kernel.Descriptor.Lent` (struct)
- `ISO.9945.Kernel.Device.Major` (struct)
- `ISO.9945.Kernel.Device.Minor` (struct)
- `ISO.9945.Kernel.File.Advice` (struct)
- `ISO.9945.Kernel.File.At` (struct)
- `ISO.9945.Kernel.File.At.Options` (struct)
- `ISO.9945.Kernel.File.Open.Mode` (struct)
- `ISO.9945.Kernel.File.Truncate` (enum)
- `ISO.9945.Kernel.IO.Vector` (enum)
- `ISO.9945.Kernel.IO.Vector.Segment` (struct)
- `ISO.9945.Kernel.Link.Symbolic.Following` (enum)
- `ISO.9945.Kernel.Pipe.Close` (enum)
- `ISO.9945.Kernel.Pipe.Descriptors` (typealias)
- `Path.Component` (typealias)

### ISO_9945_Kernel_Identity

- `ISO.9945.Kernel.Group.Database` (enum)
- `ISO.9945.Kernel.Group.Database.Entry` (struct)
- `ISO.9945.Kernel.Group.Database.Error` (enum)
- `ISO.9945.Kernel.Group.Effective` (enum)
- `ISO.9945.Kernel.Group.Real` (enum)
- `ISO.9945.Kernel.Group.Supplementary` (enum)
- `ISO.9945.Kernel.User.Database` (enum)
- `ISO.9945.Kernel.User.Database.Entry` (struct)
- `ISO.9945.Kernel.User.Database.Error` (enum)
- `ISO.9945.Kernel.User.Effective` (enum)
- `ISO.9945.Kernel.User.Login` (enum)
- `ISO.9945.Kernel.User.Login.Error` (enum)
- `ISO.9945.Kernel.User.Real` (enum)

### ISO_9945_Kernel_Lock

- `ISO.9945.Kernel.Lock.Acquire` (enum)
- `ISO.9945.Kernel.Lock.Immediate` (enum)
- `ISO.9945.Kernel.Lock.Kind` (enum)
- `ISO.9945.Kernel.Lock.Range` (enum)
- `ISO.9945.Kernel.Lock.Scope` (enum)
- `ISO.9945.Kernel.Lock.Scope.Error` (enum)
- `ISO.9945.Kernel.Lock.Token` (struct)

### ISO_9945_Kernel_Poll

- `ISO.9945.Kernel.Poll` (enum)
- `ISO.9945.Kernel.Poll.Entry` (struct)
- `ISO.9945.Kernel.Poll.Events` (struct)

### ISO_9945_Kernel_Process

- `ISO.9945.Kernel.Process.Error` (enum)
- `ISO.9945.Kernel.Process.Error.Semantic` (enum)
- `ISO.9945.Kernel.Process.Execute` (enum)
- `ISO.9945.Kernel.Process.Exit` (enum)
- `ISO.9945.Kernel.Process.Fork` (enum)
- `ISO.9945.Kernel.Process.Fork.Result` (enum)
- `ISO.9945.Kernel.Process.Group.Process` (enum)
- `ISO.9945.Kernel.Process.Group.Target` (enum)
- `ISO.9945.Kernel.Process.Kill` (enum)
- `ISO.9945.Kernel.Process.Session` (enum)
- `ISO.9945.Kernel.Process.Session.ID` (typealias)
- `ISO.9945.Kernel.Process.Spawn` (enum)
- `ISO.9945.Kernel.Process.Spawn.Actions` (struct)
- `ISO.9945.Kernel.Process.Spawn.Actions.Target` (struct)
- `ISO.9945.Kernel.Process.Spawn.Failure` (struct)
- `ISO.9945.Kernel.Process.Spawn.Identity` (struct)
- `ISO.9945.Kernel.Process.Spawn.Isolation` (enum)
- `ISO.9945.Kernel.Process.Spawn.Session` (enum)
- `ISO.9945.Kernel.Process.Spawn.Step` (enum)
- `ISO.9945.Kernel.Process.Status` (struct)
- `ISO.9945.Kernel.Process.Status.Classification` (enum)
- `ISO.9945.Kernel.Process.Status.Core` (struct)
- `ISO.9945.Kernel.Process.Status.Exit` (struct)
- `ISO.9945.Kernel.Process.Status.Stop` (struct)
- `ISO.9945.Kernel.Process.Status.Terminating` (struct)
- `ISO.9945.Kernel.Process.Wait` (enum)
- `ISO.9945.Kernel.Process.Wait.Kind` (struct)
- `ISO.9945.Kernel.Process.Wait.Options` (struct)
- `ISO.9945.Kernel.Process.Wait.Options.No` (struct)
- `ISO.9945.Kernel.Process.Wait.Result` (struct)
- `ISO.9945.Kernel.Process.Wait.Selector` (enum)

### ISO_9945_Kernel_Signal

- `ISO.9945.Kernel.Signal.Action` (enum)
- `ISO.9945.Kernel.Signal.Action.Configuration` (struct)
- `ISO.9945.Kernel.Signal.Action.Handler` (enum)
- `ISO.9945.Kernel.Signal.Action.Options` (struct)
- `ISO.9945.Kernel.Signal.Error` (enum)
- `ISO.9945.Kernel.Signal.Error.Semantic` (enum)
- `ISO.9945.Kernel.Signal.Information` (struct)
- `ISO.9945.Kernel.Signal.Information.Code` (struct)
- `ISO.9945.Kernel.Signal.Mask` (enum)
- `ISO.9945.Kernel.Signal.Mask.How` (struct)
- `ISO.9945.Kernel.Signal.Send` (enum)
- `ISO.9945.Kernel.Signal.Set` (struct)

### ISO_9945_Kernel_Socket

- `ISO.9945.Kernel.Socket.Accept` (enum)
- `ISO.9945.Kernel.Socket.Accept.Result` (struct)
- `ISO.9945.Kernel.Socket.Bind` (enum)
- `ISO.9945.Kernel.Socket.Connect` (enum)
- `ISO.9945.Kernel.Socket.Create` (enum)
- `ISO.9945.Kernel.Socket.Interface` (struct)
- `ISO.9945.Kernel.Socket.Interface.Assignment` (struct)
- `ISO.9945.Kernel.Socket.Interface.Index` (struct)
- `ISO.9945.Kernel.Socket.Listen` (enum)
- `ISO.9945.Kernel.Socket.Membership` (enum)
- `ISO.9945.Kernel.Socket.Message.Control` (enum)
- `ISO.9945.Kernel.Socket.Message.Control.Congestion` (enum)
- `ISO.9945.Kernel.Socket.Message.Control.Packet` (enum)
- `ISO.9945.Kernel.Socket.Message.Control.TrafficClass` (struct)
- `ISO.9945.Kernel.Socket.Message.Header` (struct)
- `ISO.9945.Kernel.Socket.Message.Header.Control` (struct)
- `ISO.9945.Kernel.Socket.Message.Header.Name` (struct)
- `ISO.9945.Kernel.Socket.Message.Header.Vectors` (struct)
- `ISO.9945.Kernel.Socket.Name` (enum)
- `ISO.9945.Kernel.Socket.Option` (enum)
- `ISO.9945.Kernel.Socket.Option.Level` (struct)
- `ISO.9945.Kernel.Socket.Option.Linger` (enum)
- `ISO.9945.Kernel.Socket.Option.Name` (struct)
- `ISO.9945.Kernel.Socket.Option.Setting` (enum)
- `ISO.9945.Kernel.Socket.Pair` (enum)
- `ISO.9945.Kernel.Socket.Pair.Descriptors` (typealias)
- `ISO.9945.Kernel.Socket.Receive` (enum)
- `ISO.9945.Kernel.Socket.Receive.Datagram` (struct)
- `ISO.9945.Kernel.Socket.Send` (enum)

### ISO_9945_Kernel_Socket_Address

- `ISO.9945.Kernel.Socket.Address` (enum)
- `ISO.9945.Kernel.Socket.Address.Family` (struct)
- `ISO.9945.Kernel.Socket.Address.IPv4` (struct)
- `ISO.9945.Kernel.Socket.Address.IPv6` (struct)
- `ISO.9945.Kernel.Socket.Address.Info` (struct)
- `ISO.9945.Kernel.Socket.Address.Info.Error` (enum)
- `ISO.9945.Kernel.Socket.Address.Info.Hints` (struct)
- `ISO.9945.Kernel.Socket.Address.Info.List` (struct)
- `ISO.9945.Kernel.Socket.Address.Info.Options` (struct)
- `ISO.9945.Kernel.Socket.Address.Length` (typealias)
- `ISO.9945.Kernel.Socket.Address.Storage` (struct)
- `ISO.9945.Kernel.Socket.Address.Unix` (struct)
- `ISO.9945.Kernel.Socket.Address.Unix.Error` (enum)
- `ISO.9945.Kernel.Socket.Address.Unix.Path` (struct)
- `ISO.9945.Kernel.Socket.Kind` (struct)

### ISO_9945_Kernel_System

- `ISO.9945.Kernel.Name` (struct)
- `ISO.9945.Kernel.Random` (enum)
- `ISO.9945.Kernel.Resource` (struct)
- `ISO.9945.Kernel.Resource.Limit` (struct)
- `ISO.9945.Kernel.Resource.Limit.Error` (enum)
- `ISO.9945.Kernel.Resource.Usage` (struct)
- `ISO.9945.Kernel.Resource.Usage.Faults` (struct)
- `ISO.9945.Kernel.Resource.Usage.Scope` (struct)
- `ISO.9945.Kernel.Resource.Usage.Switches` (struct)

### ISO_9945_Kernel_Terminal

- `ISO.9945.Kernel.TTY` (enum)
- `ISO.9945.Kernel.TTY.Size` (struct)
- `ISO.9945.Kernel.Termios` (enum)
- `ISO.9945.Kernel.Termios.Attributes` (struct)
- `ISO.9945.Kernel.Termios.Attributes.Action` (struct)
- `ISO.9945.Kernel.Termios.Attributes.Storage` (struct)

### ISO_9945_Kernel_Test_Support

- `KernelIOTest` (enum)
- `KernelIOTest.Temporary` (enum)
- `KernelThreadTest` (enum)
- `KernelThreadTest.Harness` (class)
- `KernelThreadTest.Timeout` (struct)
- `POSIXTestHelper` (enum)
- `TestExecutable` (enum)
- `TestExecutable.Failure` (enum)
- `TestExecutable.NotFound` (struct)

### ISO_9945_Kernel_Thread

- `ISO.9945.Kernel.Thread` (enum)
- `ISO.9945.Kernel.Thread.Attributes` (struct)
- `ISO.9945.Kernel.Thread.Attributes.Stack` (struct)
- `ISO.9945.Kernel.Thread.Condition` (class)
- `ISO.9945.Kernel.Thread.Error` (enum)
- `ISO.9945.Kernel.Thread.Handle` (struct)
- `ISO.9945.Kernel.Thread.Handle.Identity` (struct)
- `ISO.9945.Kernel.Thread.Key` (class)
- `ISO.9945.Kernel.Thread.Mutex` (class)
- `ISO.9945.Kernel.Thread.Mutex.Checked` (struct)
- `ISO.9945.Kernel.Thread.Mutex.Lock` (struct)
- `ISO.9945.Kernel.Thread.Mutex.Lock.Error` (enum)
- `ISO.9945.Kernel.Thread.Scheduling` (struct)
- `ISO.9945.Kernel.Thread.Scheduling.Policy` (struct)

### ISO_9945_Loader

- `ISO.9945.Loader` (typealias)
- `Loader.Library.Options` (struct)

### ISO_9945_Shell_Command_Language

- `ISO.9945.ShellCommandLanguage` (enum)
- `ISO.9945.ShellCommandLanguage.Assignment` (struct)
- `ISO.9945.ShellCommandLanguage.Command` (enum)
- `ISO.9945.ShellCommandLanguage.Command.Simple` (struct)
- `ISO.9945.ShellCommandLanguage.Expansion` (struct)
- `ISO.9945.ShellCommandLanguage.Options` (struct)
- `ISO.9945.ShellCommandLanguage.Program` (struct)
- `ISO.9945.ShellCommandLanguage.Program.Element` (enum)
- `ISO.9945.ShellCommandLanguage.Redirection` (struct)
- `ISO.9945.ShellCommandLanguage.Redirection.HereDocument` (struct)
- `ISO.9945.ShellCommandLanguage.Redirection.Operator` (enum)
- `ISO.9945.ShellCommandLanguage.Word` (struct)
- `ISO.9945.ShellCommandLanguage.Word.Parameter` (struct)
- `ISO.9945.ShellCommandLanguage.Word.Part` (enum)
- `ISO.9945.ShellCommandLanguage.Word.Quoting` (enum)

### ISO_9945_Utility

- `ISO.9945.Utility` (enum)
- `ISO.9945.Utility.Argument` (enum)
- `ISO.9945.Utility.Invocation` (struct)
- `ISO.9945.Utility.Name` (struct)
- `ISO.9945.Utility.Name.Error` (enum)
- `ISO.9945.Utility.Operand` (struct)
- `ISO.9945.Utility.Option` (struct)
- `ISO.9945.Utility.Option.Argument` (struct)
- `ISO.9945.Utility.Option.Error` (enum)

### ISO_9945_Utility_Coder

- `ISO.9945.Utility.Coding` (typealias)
- `ISO.9945.Utility.Invocation.Coder` (struct)
- `ISO.9945.Utility.Invocation.Coder.Error` (enum)
- `ISO.9945.Utility.Name.Coder` (struct)
- `ISO.9945.Utility.Name.Coder.Error` (enum)
- `ISO.9945.Utility.Operand.Coder` (struct)
- `ISO.9945.Utility.Operand.Coder.Error` (enum)
- `ISO.9945.Utility.Option.Coder` (struct)
- `ISO.9945.Utility.Option.Coder.Error` (enum)

### ISO_9945_Utility_Syntax

- `ISO.9945.UtilitySyntax` (enum)
- `ISO.9945.UtilitySyntax.Error` (enum)
- `ISO.9945.UtilitySyntax.Guideline` (enum)
- `ISO.9945.UtilitySyntax.Guideline.G1` (enum)
- `ISO.9945.UtilitySyntax.Guideline.G10` (enum)
- `ISO.9945.UtilitySyntax.Guideline.G11` (enum)
- `ISO.9945.UtilitySyntax.Guideline.G12` (enum)
- `ISO.9945.UtilitySyntax.Guideline.G13` (enum)
- `ISO.9945.UtilitySyntax.Guideline.G14` (enum)
- `ISO.9945.UtilitySyntax.Guideline.G2` (enum)
- `ISO.9945.UtilitySyntax.Guideline.G3` (enum)
- `ISO.9945.UtilitySyntax.Guideline.G4` (enum)
- `ISO.9945.UtilitySyntax.Guideline.G5` (enum)
- `ISO.9945.UtilitySyntax.Guideline.G6` (enum)
- `ISO.9945.UtilitySyntax.Guideline.G7` (enum)
- `ISO.9945.UtilitySyntax.Guideline.G8` (enum)
- `ISO.9945.UtilitySyntax.Guideline.G9` (enum)
- `ISO.9945.UtilitySyntax.Token` (struct)
- `ISO.9945.UtilitySyntax.Token.Kind` (enum)
- `ISO.9945.UtilitySyntax.Tokenizer` (struct)
- `ISO.9945.UtilitySyntax.Tokenizer.Body` (typealias)
- `ISO.9945.UtilitySyntax.Tokenizer.Input` (typealias)
- `ISO.9945.UtilitySyntax.Tokenizer.Output` (typealias)

### ISO_9945_Utility_Write

- `ISO.9945.Utility.Write` (struct)
- `ISO.9945.Utility.Write.Manner` (enum)
- `ISO.9945.Utility.Write.Rule` (struct)
- `ISO.9945.Utility.Write.Rule.Effect` (enum)
- `ISO.9945.Utility.Write.Rule.Operands` (enum)
- `ISO.9945.Utility.Write.Table` (struct)

# 시험용 가짜 atlas.exe 를 만듭니다. 인터넷도, 실제 계정도 쓰지 않습니다.
# FAKE_ATLAS_MODE = ok | loggedout | logoutfail | hang | empty | noheader
# FAKE_ATLAS_LOG  = 받은 인자를 "|" 로 이어 한 줄씩 적는 파일
function New-FakeAtlas([string]$Dir) {
  [void](New-Item -ItemType Directory -Path $Dir -Force)
  $exe = Join-Path $Dir 'atlas.exe'
  $cached = Join-Path ([IO.Path]::GetTempPath()) 'mdbkit_fake_atlas_v3.exe'
  if (-not (Test-Path $cached)) {
    $cs = @'
using System;
using System.IO;
using System.Threading;
class FakeAtlas {
  const string Pid = "0123456789abcdef01234567";
  static int Fail(string m) { Console.Error.WriteLine("Error: " + m); return 1; }
  static int Main(string[] a) {
    string mode = Environment.GetEnvironmentVariable("FAKE_ATLAS_MODE") ?? "ok";
    string log = Environment.GetEnvironmentVariable("FAKE_ATLAS_LOG");
    string all = string.Join("|", a);
    if (!string.IsNullOrEmpty(log)) File.AppendAllText(log, all + Environment.NewLine);
    if (mode == "hang") { Thread.Sleep(600000); return 0; }
    bool json = all.EndsWith("-o|json");
    bool outed = mode == "loggedout";
    if (all == "--version") {
      Console.WriteLine("atlascli version: 1.56.0");
      Console.WriteLine("git version: 0000000");
      Console.WriteLine("Go version: go1.24");
      Console.WriteLine("   os: windows");
      Console.WriteLine("   arch: amd64");
      Console.WriteLine("   compiler: gc");
      return 0;
    }
    if (all == "auth|whoami") {
      if (outed) return Fail("not logged in with an Atlas account, Service Account or API key");
      Console.WriteLine("Logged in as tester@example.com account");
      return 0;
    }
    if (all == "auth|login" || all == "config|init") { Console.WriteLine("Successfully logged in"); return 0; }
    if (all == "config|list") {
      if (mode == "noheader") { Console.WriteLine("a new output format"); return 0; }
      Console.WriteLine("PROFILE NAME");
      Console.WriteLine("default");
      Console.WriteLine("work");
      return 0;
    }
    if (all.StartsWith("auth|logout")) {
      if (mode == "logoutfail" && all.EndsWith("-P|work")) return Fail("logout failed");
      Console.WriteLine("Successfully logged out");
      return 0;
    }
    if (all.StartsWith("config|describe")) {
      if (json) Console.WriteLine("{\"project_id\":\"" + Pid + "\"}");
      else {
        Console.WriteLine("SETTING           VALUE");
        Console.WriteLine("project_id        " + Pid);
        Console.WriteLine("private_api_key   SECRET123");
      }
      return 0;
    }
    if (all.StartsWith("config|set")) { Console.WriteLine("Updated property 'project_id'"); return 0; }
    if (all.StartsWith("projects|list") || all.StartsWith("clusters|list") || all.StartsWith("organizations|list")) {
      if (outed) return Fail("unauthorized");
      if (mode == "empty") { Console.WriteLine("{\"totalCount\":0}"); return 0; }
      if (all.StartsWith("projects")) Console.WriteLine("{\"results\":[{\"id\":\"" + Pid + "\",\"name\":\"demo\"}]}");
      else if (all.StartsWith("clusters")) Console.WriteLine("{\"results\":[{\"name\":\"Cluster0\",\"stateName\":\"IDLE\",\"mongoDBVersion\":\"8.0.0\"}]}");
      else Console.WriteLine("{\"results\":[{\"id\":\"" + Pid + "\",\"name\":\"my org\"}]}");
      return 0;
    }
    if (all == "--help") { Console.WriteLine("CLI tool to manage MongoDB Atlas."); return 0; }
    return Fail("unknown command");
  }
}
'@
    Add-Type -TypeDefinition $cs -OutputAssembly $cached -OutputType ConsoleApplication
  }
  Copy-Item $cached $exe -Force
  $exe
}

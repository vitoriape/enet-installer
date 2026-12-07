using System;
using System.Diagnostics;
using System.IO;
using System.Collections.Generic;
using System.Web.Script.Serialization;
using System.Reflection;
using System.Threading.Tasks;
using System.Windows.Forms;
[assembly: AssemblyTitle("Enet Installer")]
[assembly: AssemblyVersion("1.1.0.0")]
class Launcher : Form {
 const string Client="https://www.easecontroller.com/main/01_enet_ModControllerDK/00_System_sdll_File/Enet.application";
 TextBox folder=new TextBox(); CheckBox smart=new CheckBox(); Button install=new Button(); Label status=new Label();
 static string Q(string s){return "\""+s.TrimEnd('\\')+"\"";}
 [STAThread] static int Main(string[] args){
  if(args.Length>=2 && args[0]=="--worker"){
   string temp=Path.Combine(Path.GetTempPath(),"EnetInstaller-"+Guid.NewGuid().ToString("N"));Directory.CreateDirectory(temp);
   try {string script=Path.Combine(temp,"Install-Enet.ps1");using(var s=Assembly.GetExecutingAssembly().GetManifestResourceStream("Install-Enet.ps1"))using(var f=File.Create(script)){s.CopyTo(f);}
    var p=Process.Start(new ProcessStartInfo("powershell.exe","-NoProfile -NonInteractive -ExecutionPolicy Bypass -File "+Q(script)+" -SourceDirectory "+Q(args[1])+(Array.IndexOf(args,"--disable-smartscreen")>=0?" -DisableSmartScreen":"")){UseShellExecute=false,CreateNoWindow=true});p.WaitForExit();return p.ExitCode;
   }finally{Directory.Delete(temp,true);}
  }
  Application.EnableVisualStyles();Application.SetCompatibleTextRenderingDefault(false);Application.Run(new Launcher());return 0;
 }
 Launcher(){
  Text="Enet Installer";ClientSize=new System.Drawing.Size(560,295);FormBorderStyle=FormBorderStyle.FixedDialog;MaximizeBox=false;StartPosition=FormStartPosition.CenterScreen;Font=new System.Drawing.Font("Segoe UI",10);
  Controls.Add(new Label{Text="Enet",Left=24,Top=18,Width=450,Height=35,Font=new System.Drawing.Font("Segoe UI",20,System.Drawing.FontStyle.Bold)});
  Controls.Add(new Label{Text="Installation files",Left=24,Top=68,Width=200});folder.SetBounds(24,95,410,28);folder.Text=File.Exists(Path.Combine(AppDomain.CurrentDomain.BaseDirectory,"CR13SP29MSI32_0-10010309.MSI"))?AppDomain.CurrentDomain.BaseDirectory:Path.Combine(AppDomain.CurrentDomain.BaseDirectory,"installers");Controls.Add(folder);
  var browse=new Button{Text="Browse",Left=444,Top=93,Width=90,Height=30};browse.Click+=(s,e)=>{using(var d=new FolderBrowserDialog()){if(d.ShowDialog()==DialogResult.OK)folder.Text=d.SelectedPath;}};Controls.Add(browse);
  smart.Text="Disable Explorer and Edge SmartScreen (reduces protection)";smart.SetBounds(24,137,510,26);Controls.Add(smart);
  var sac=new LinkLabel{Text="Smart App Control settings",Left=24,Top=171,Width=300};sac.LinkClicked+=(s,e)=>Process.Start("windowsdefender://smartscreen/");Controls.Add(sac);
  status.SetBounds(24,204,510,26);status.Text="Ready";Controls.Add(status);
  install.Text="Install and open Enet";install.SetBounds(294,244,240,34);install.Click+=async(s,e)=>await Install();Controls.Add(install);
  FormClosing+=(s,e)=>{if(!install.Enabled){e.Cancel=true;MessageBox.Show("Wait for the installation to finish before closing.");}};
 }
 async Task Install(){
  if(!Directory.Exists(folder.Text)){MessageBox.Show("Select the folder containing the vendor installation files.");return;}
  install.Enabled=false;folder.Enabled=false;smart.Enabled=false;status.Text="Installing prerequisites. Please wait...";
  try{
   var info=new ProcessStartInfo(Application.ExecutablePath,"--worker "+Q(Path.GetFullPath(folder.Text))+(smart.Checked?" --disable-smartscreen":"")){UseShellExecute=true,Verb="runas"};
   int code=await Task.Run(()=>{using(var p=Process.Start(info)){p.WaitForExit();return p.ExitCode;}});
   if(code==3010){status.Text="Restart required";MessageBox.Show("Prerequisites installed. Restart Windows, then run this installer again to open Enet.","Enet Installer");return;}
   if(code!=0){status.Text="Installation failed";string report=Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.CommonApplicationData),"EnetInstaller","status.json");string detail="Installation failed.";try{var data=new JavaScriptSerializer().Deserialize<Dictionary<string,object>>(File.ReadAllText(report));if(data.ContainsKey("Error"))detail=Convert.ToString(data["Error"]);}catch{}MessageBox.Show(detail+"\n\nReport: "+report,"Enet Installer",MessageBoxButtons.OK,MessageBoxIcon.Error);return;}
   Process.Start(new ProcessStartInfo("rundll32.exe","dfshim.dll,ShOpenVerbApplication "+Q(Client)){UseShellExecute=true});
   status.Text="Prerequisites installed. Enet launch requested.";MessageBox.Show("Prerequisites installed. Complete the Enet ClickOnce confirmation if prompted.","Enet Installer");
  }catch(Exception e){status.Text="Installation not completed";MessageBox.Show(e.Message,"Enet Installer",MessageBoxButtons.OK,MessageBoxIcon.Error);}
  finally{install.Enabled=true;folder.Enabled=true;smart.Enabled=true;}
 }
}

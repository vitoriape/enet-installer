using System;
using System.Diagnostics;
using System.IO;
using System.Collections.Generic;
using System.Web.Script.Serialization;
using System.Reflection;
using System.Threading.Tasks;
using System.Windows.Forms;
[assembly: AssemblyTitle("Enet Installer")]
[assembly: AssemblyVersion("1.2.0.0")]
public class Launcher : Form {
 const string Client="https://www.easecontroller.com/main/01_enet_ModControllerDK/00_System_sdll_File/Enet.application";
 TextBox folder=new TextBox(); CheckBox smart=new CheckBox(); Button install=new Button(); Label status=new Label();
 Panel body=new Panel(); Button back=new Button(); Button cancel=new Button(); ComboBox language=new ComboBox();
 Label heading=new Label(); Label intro=new Label(); ProgressBar progress=new ProgressBar();
 DateTime runStarted; bool busy=false; int page=0; bool portuguese=true; System.Windows.Forms.Timer ticker=new System.Windows.Forms.Timer();
 string T(string pt,string en){return portuguese?pt:en;}
 string ReportPath {get{return Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.CommonApplicationData),"EnetInstaller","status.json");}}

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
 public Launcher(){
  Text="Enet Setup";ClientSize=new System.Drawing.Size(760,480);FormBorderStyle=FormBorderStyle.FixedDialog;MaximizeBox=false;StartPosition=FormStartPosition.CenterScreen;AutoScaleMode=AutoScaleMode.Dpi;Font=new System.Drawing.Font("Segoe UI",10);BackColor=System.Drawing.Color.White;
  var art=new Artwork{Left=0,Top=0,Width=206,Height=420};Controls.Add(art);
  body.SetBounds(230,28,502,370);Controls.Add(body);
  var footer=new Panel{Left=0,Top=420,Width=760,Height=60,BackColor=System.Drawing.Color.FromArgb(245,247,250)};Controls.Add(footer);
  footer.Paint+=(s,e)=>e.Graphics.DrawLine(System.Drawing.Pens.LightGray,0,0,760,0);
  back.SetBounds(425,14,92,32);install.SetBounds(527,14,102,32);cancel.SetBounds(639,14,96,32);
  foreach(var b in new[]{back,install,cancel}){b.FlatStyle=FlatStyle.Flat;b.FlatAppearance.BorderColor=System.Drawing.Color.FromArgb(203,213,225);footer.Controls.Add(b);}
  install.BackColor=System.Drawing.Color.FromArgb(20,97,180);install.ForeColor=System.Drawing.Color.White;install.FlatAppearance.BorderSize=0;
  back.Click+=(s,e)=>{if(page>0){page--;Render();}};
  install.Click+=async(s,e)=>{if(page==0){page=1;Render();}else if(page==1){await Install();}else if(page==3){Close();}};
  cancel.Click+=(s,e)=>Close();
  language.DropDownStyle=ComboBoxStyle.DropDownList;language.Items.AddRange(new object[]{"Português (Brasil)","English"});language.SelectedIndex=0;
  language.SelectedIndexChanged+=(s,e)=>{portuguese=language.SelectedIndex==0;Render();};
  folder.Text=File.Exists(Path.Combine(AppDomain.CurrentDomain.BaseDirectory,"CR13SP29MSI32_0-10010309.MSI"))?AppDomain.CurrentDomain.BaseDirectory:Path.Combine(AppDomain.CurrentDomain.BaseDirectory,"installers");
  ticker.Interval=1500;ticker.Tick+=(s,e)=>{try{if(File.GetLastWriteTime(ReportPath)<runStarted)return;var d=new JavaScriptSerializer().Deserialize<Dictionary<string,object>>(File.ReadAllText(ReportPath));if(d.ContainsKey("Stage"))status.Text=T("Etapa: ","Stage: ")+Convert.ToString(d["Stage"]);}catch{}};
  FormClosing+=(s,e)=>{if(busy){e.Cancel=true;MessageBox.Show(T("Aguarde a conclusão da instalação.","Wait for installation to finish."),Text);}};
  FormClosed+=(s,e)=>ticker.Dispose();Render();
 }
 Label Label(string text,int top,int height,bool bold=false){var l=new Label{Text=text,Left=0,Top=top,Width=494,Height=height,ForeColor=System.Drawing.Color.FromArgb(51,65,85)};if(bold)l.Font=new System.Drawing.Font("Segoe UI",18,System.Drawing.FontStyle.Bold);body.Controls.Add(l);return l;}
 void Render(){
  // Retain option controls and their values when navigating between pages.
  foreach(Control c in new Control[]{folder,smart,language,status,progress})if(c.Parent!=null)c.Parent.Controls.Remove(c);
  while(body.Controls.Count>0){var c=body.Controls[0];body.Controls.RemoveAt(0);c.Dispose();}
  back.Text=T("< Voltar","< Back");cancel.Text=T("Cancelar","Cancel");back.Visible=page==1;back.Enabled=!busy;cancel.Enabled=!busy;install.Enabled=!busy;
  if(page==0){
   Label(T("Bem-vindo ao instalador do Enet","Welcome to Enet Setup"),0,85,true);
   Label(T("Tudo pronto para preparar seu computador.","Get your computer ready for Enet."),100,40);
   Label(T("Crystal Reports  •  .NET Framework\nPDFCreator  •  Fonte de código de barras","Crystal Reports  •  .NET Framework\nPDFCreator  •  Barcode font"),154,70);
   Label(T("Idioma da instalação","Setup language"),254,26);language.SetBounds(0,286,350,30);body.Controls.Add(language);install.Text=T("Avançar >","Next >");
  }else if(page==1){
   Label(T("Opções de instalação","Installation options"),0,52,true);
   Label(T("Pasta com os arquivos de instalação","Folder containing the installation files"),72,28);folder.SetBounds(0,105,382,29);body.Controls.Add(folder);
   var browse=new Button{Text=T("Procurar…","Browse…"),Left=392,Top=103,Width=102,Height=32};browse.Click+=(s,e)=>{using(var d=new FolderBrowserDialog()){d.SelectedPath=folder.Text;if(d.ShowDialog(this)==DialogResult.OK)folder.Text=d.SelectedPath;}};body.Controls.Add(browse);
   Label(T("Componentes compatíveis já instalados serão mantidos.","Compatible installed components will be kept."),151,42);
   smart.Text=T("Desativar SmartScreen do Explorer e Edge","Disable Explorer and Edge SmartScreen");smart.SetBounds(0,210,494,28);body.Controls.Add(smart);
   Label(T("Opcional. Reduz a proteção de reputação e downloads.","Optional. Reduces reputation and download protection."),243,42);
   var link=new LinkLabel{Text=T("Configurar Smart App Control no Windows","Configure Smart App Control in Windows"),Left=0,Top=304,Width=494,Height=32};link.LinkClicked+=(s,e)=>Process.Start("windowsdefender://smartscreen/");body.Controls.Add(link);install.Text=T("Instalar","Install");
  }else if(page==2){
   Label(T("Preparando seu computador","Preparing your computer"),0,85,true);
   Label(T("Aguarde enquanto os componentes do Enet são verificados e instalados.","Please wait while the Enet components are checked and installed."),105,65);
   progress.Style=ProgressBarStyle.Marquee;progress.SetBounds(0,211,494,18);body.Controls.Add(progress);status.SetBounds(0,251,494,75);body.Controls.Add(status);install.Text=T("Instalando…","Installing…");
  }else{
   Label(heading.Text,0,92,true);Label(intro.Text,115,180);install.Text=T("Concluir","Finish");cancel.Visible=false;back.Visible=false;
  }
 }
 void Finish(string title,string text){busy=false;ticker.Stop();heading.Text=title;intro.Text=text;page=3;Render();}
 async Task Install(){
  if(!Directory.Exists(folder.Text)){MessageBox.Show(this,T("Selecione a pasta com os arquivos do fornecedor.","Select the folder containing the vendor installation files."),Text);return;}
  string source=Path.GetFullPath(folder.Text);bool disable=smart.Checked;runStarted=DateTime.Now;busy=true;page=2;status.Text=T("Solicitando permissão de administrador…","Requesting administrator permission…");Render();ticker.Start();
  try{
   var info=new ProcessStartInfo(Application.ExecutablePath,"--worker "+Q(source)+(disable?" --disable-smartscreen":"")){UseShellExecute=true,Verb="runas"};
   int code=await Task.Run(()=>{using(var p=Process.Start(info)){p.WaitForExit();return p.ExitCode;}});
   if(code==3010){Finish(T("Reinicie o Windows","Restart Windows"),T("Os componentes foram instalados. Reinicie o computador e execute este instalador novamente para abrir o Enet.","The components are installed. Restart your computer, then run this installer again to open Enet."));return;}
   if(code!=0){string detail=T("A instalação não foi concluída.","Installation was not completed.");try{var data=new JavaScriptSerializer().Deserialize<Dictionary<string,object>>(File.ReadAllText(ReportPath));if(data.ContainsKey("Error"))detail=Convert.ToString(data["Error"]);}catch{}Finish(T("Não foi possível instalar","Unable to install"),detail+"\n\n"+ReportPath);return;}
   Process.Start(new ProcessStartInfo("rundll32.exe","dfshim.dll,ShOpenVerbApplication "+Client){UseShellExecute=true});
   Finish(T("Computador preparado","Your computer is ready"),T("Os componentes foram verificados e instalados.\n\nA abertura do Enet foi solicitada. Conclua a instalação ClickOnce se aparecer uma confirmação do fornecedor.","The components have been checked and installed.\n\nEnet launch has been requested. Complete the ClickOnce installation if the vendor displays a confirmation."));
  }catch(System.ComponentModel.Win32Exception e){if(e.NativeErrorCode==1223){busy=false;ticker.Stop();page=1;Render();MessageBox.Show(this,T("A permissão de administrador foi cancelada.","Administrator permission was cancelled."),Text);}else Finish(T("Não foi possível continuar","Unable to continue"),e.Message);}
  catch(Exception e){Finish(T("Não foi possível continuar","Unable to continue"),e.Message);}
 }
}
class Artwork:Panel{
 public Artwork(){DoubleBuffered=true;}
 protected override void OnPaint(PaintEventArgs e){
  base.OnPaint(e);var g=e.Graphics;g.SmoothingMode=System.Drawing.Drawing2D.SmoothingMode.AntiAlias;
  using(var brush=new System.Drawing.Drawing2D.LinearGradientBrush(ClientRectangle,System.Drawing.Color.FromArgb(12,64,126),System.Drawing.Color.FromArgb(72,44,122),70f))g.FillRectangle(brush,ClientRectangle);
  using(var pen=new System.Drawing.Pen(System.Drawing.Color.FromArgb(55,255,255,255),1.2f)){
   var pts=new[]{new System.Drawing.Point(12,260),new System.Drawing.Point(110,215),new System.Drawing.Point(185,283),new System.Drawing.Point(60,345),new System.Drawing.Point(161,391)};
   g.DrawLines(pen,pts);g.DrawLine(pen,pts[0],pts[3]);g.DrawLine(pen,pts[1],pts[4]);g.DrawLine(pen,pts[2],pts[4]);
   foreach(var pt in pts)using(var b=new System.Drawing.SolidBrush(System.Drawing.Color.FromArgb(190,219,234,254)))g.FillEllipse(b,pt.X-3,pt.Y-3,6,6);
  }
  using(var font=new System.Drawing.Font("Segoe UI",31,System.Drawing.FontStyle.Bold))g.DrawString("E.net",font,System.Drawing.Brushes.White,27,69);
  using(var font=new System.Drawing.Font("Segoe UI",10))g.DrawString("SETUP",font,System.Drawing.Brushes.LightBlue,32,130);
 }
}

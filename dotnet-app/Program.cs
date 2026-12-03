using UglyToad.PdfPig.Content;
using UglyToad.PdfPig.Core;
using UglyToad.PdfPig.Fonts.Standard14Fonts;
using UglyToad.PdfPig.Writer;

const string Message = "Hello, .NET!";

Console.WriteLine(Message);
Console.WriteLine($"PDF written to {ExportPdf("hello.pdf")}");

static string ExportPdf(string path)
{
    using var builder = new PdfDocumentBuilder();
    var font = builder.AddStandard14Font(Standard14Font.Helvetica);
    var page = builder.AddPage(PageSize.A4);
    page.AddText(Message, 24, new PdfPoint(72, 750), font);
    File.WriteAllBytes(path, builder.Build());
    return path;
}

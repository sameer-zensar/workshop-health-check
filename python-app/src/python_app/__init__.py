from fpdf import FPDF

MESSAGE = "Hello, Python!"


def export_pdf(path: str = "hello.pdf") -> str:
    pdf = FPDF()
    pdf.add_page()
    pdf.set_font("Helvetica", size=24)
    pdf.cell(text=MESSAGE)
    pdf.output(path)
    return path


def main() -> None:
    print(MESSAGE)
    print(f"PDF written to {export_pdf()}")

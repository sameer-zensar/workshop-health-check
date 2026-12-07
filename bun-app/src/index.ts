import PDFDocument from "pdfkit";

const MESSAGE = "Hello, Bun!";

async function exportPdf(path = "hello.pdf"): Promise<string> {
	const doc = new PDFDocument();
	const chunks: Buffer[] = [];
	doc.on("data", (chunk: Buffer) => chunks.push(chunk));
	const done = new Promise<void>((resolve) => doc.on("end", resolve));
	doc.fontSize(24).text(MESSAGE);
	doc.end();
	await done;
	await Bun.write(path, Buffer.concat(chunks));
	return path;
}

console.log(MESSAGE);
console.log(`PDF written to ${await exportPdf()}`);

package main

import (
	"fmt"
	"log"

	"github.com/johnfercher/maroto/v2"
	"github.com/johnfercher/maroto/v2/pkg/components/text"
	"github.com/johnfercher/maroto/v2/pkg/props"
)

const message = "Hello, Go!"

func exportPDF(path string) error {
	m := maroto.New()
	m.AddRows(text.NewRow(20, message, props.Text{Size: 24}))

	doc, err := m.Generate()
	if err != nil {
		return err
	}
	return doc.Save(path)
}

func main() {
	fmt.Println(message)
	const path = "hello.pdf"
	if err := exportPDF(path); err != nil {
		log.Fatal(err)
	}
	fmt.Printf("PDF written to %s\n", path)
}

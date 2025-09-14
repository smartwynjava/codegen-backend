package com.fastcode.codegen;

import java.io.File;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;

import javax.xml.parsers.DocumentBuilder;
import javax.xml.parsers.DocumentBuilderFactory;
import javax.xml.parsers.ParserConfigurationException;
import javax.xml.transform.OutputKeys;
import javax.xml.transform.Transformer;
import javax.xml.transform.TransformerConfigurationException;
import javax.xml.transform.TransformerException;
import javax.xml.transform.TransformerFactory;
import javax.xml.transform.dom.DOMSource;
import javax.xml.transform.stream.StreamResult;

import org.w3c.dom.Node;
import org.apache.commons.lang.StringUtils;
import org.springframework.stereotype.Component;
import org.w3c.dom.Document;
import org.w3c.dom.Element;
import org.w3c.dom.NodeList;
import org.xml.sax.SAXException;

import com.fastcode.entitycodegen.FieldDetails;

@Component
public class SchemaFileModifier {

	public void removeInvalidSchemaTags(String filePath, String schema) {

		File xmlFile = new File(filePath);
		Document doc = buildDocument(xmlFile);
		if(doc !=null) {
			System.out.println("schemaaaa " + schema);
			deleteElement(doc, schema);
			closeDocument(doc, filePath);
		}
	}

	public void updateInvalidColumnType(String filePath, String databaseType) {

		File xmlFile = new File(filePath);
		Document doc = buildDocument(xmlFile);
		if(doc !=null) {
			addTypeNameAttribute(doc);
			if(databaseType.equalsIgnoreCase("postgresql")) {
				updateAttributeValue(doc);
			}
			else if(databaseType.equalsIgnoreCase("h2")) {
				updateAttributeValueForH2(doc);	
			}
			closeDocument(doc, filePath);
		}
	}

	public void addPrimaryKeyTag(String filePath,Map<String,List<FieldDetails>> pkDetailsList, String dbType) {

		File xmlFile = new File(filePath);
		Document doc = buildDocument(xmlFile);
		if(doc !=null) {
			addElement(doc, pkDetailsList, dbType);
			closeDocument(doc, filePath);
		}
	}

	private Document buildDocument(File xmlFile) {

		DocumentBuilderFactory dbFactory = DocumentBuilderFactory.newInstance();
		DocumentBuilder dBuilder;
		try {
			dBuilder = dbFactory.newDocumentBuilder();
			Document doc = dBuilder.parse(xmlFile);
			doc.getDocumentElement().normalize();

			return doc;


		} catch (SAXException | ParserConfigurationException | IOException e1) {
			e1.printStackTrace();
		}

		return null;
	}

	private void closeDocument(Document doc, String filePath) {

		try {
			doc.getDocumentElement().normalize();
			TransformerFactory transformerFactory = TransformerFactory.newInstance();
			Transformer transformer;

			transformer = transformerFactory.newTransformer();

			DOMSource source = new DOMSource(doc);
			StreamResult result = new StreamResult(new File(filePath));
			transformer.setOutputProperty(OutputKeys.INDENT, "yes");
			transformer.transform(source, result);
			System.out.println("XML file updated successfully");
		} catch (TransformerException e) {
			e.printStackTrace();
		}
	}

	private static void addElement(Document doc, Map<String,List<FieldDetails>> pkDetailsList, String dbType) {
		NodeList tables = doc.getElementsByTagName("table");
		Element element = null;

		Map<String,List<FieldDetails>> treeMap = new TreeMap<>(String.CASE_INSENSITIVE_ORDER);
		treeMap.putAll(pkDetailsList);

		//loop for each tables
		for(int i=0; i<tables.getLength();i++){
			element = (Element) tables.item(i);
			String tableName = element.getAttribute("name");

			if(tableName.contains("\"")) {
				tableName = tableName.replace("\"", "");
			}

			if(treeMap.containsKey(tableName)) {
				List<FieldDetails> fdList = treeMap.get(tableName);
				if(fdList.size()==1) {
					Element pkElement = doc.createElement("pk");
					pkElement.setAttribute("name",element.getAttribute("name").concat("_pkey"));
					String colName = fdList.get(0).getAnnoColName();
					if(dbType.equalsIgnoreCase("postgresql")) {
						if(colName.matches(".*[A-Z].*")) {
							colName = "\"" +colName+ "\"";
						}
					}

					pkElement.setAttribute("column",colName);
					element.appendChild(pkElement);

				} else if(fdList.size() > 1) {
					Element pkElement = doc.createElement("pk");
					pkElement.setAttribute("name",element.getAttribute("name").concat("_pkey"));
					for(FieldDetails fd: fdList) {
						String colName = fd.getAnnoColName();
						if(!colName.contains("_") && colName.matches(".*[A-Z].*")) {
							colName = "\"" +colName+ "\"";
						}
						Element onElement = doc.createElement("on");
						onElement.setAttribute("column", colName);
						pkElement.appendChild(onElement);
					}
					element.appendChild(pkElement);

				}
			}

		}
	}

	private static void deleteElement(Document doc, String schema) {
		NodeList schemas = doc.getElementsByTagName("schema");
		Element element = null;

		//loop for each schema
		int size = schemas.getLength();
		List<Element> schemaList = new ArrayList<>();
		for(int i=0; i<size;i++){
			element = (Element) schemas.item(i);
			String schemaName = element.getAttribute("name");
			if(schemaName.contains("\"")) {
				schemaName = schemaName.replace("\"", "");
			}
			if(!StringUtils.isBlank(schemaName) && !schemaName.equalsIgnoreCase(schema)) {
				schemaList.add(element);
			}
		}

		//deleting not required schema tags
		for(Element e : schemaList) {
			e.getParentNode().removeChild(e);
		}

	}

	private static void updateAttributeValue(Document doc) {
		NodeList columns = doc.getElementsByTagName("column");
		Element element = null;
		//loop for each column
		for(int i=0; i<columns.getLength();i++) {
			element = (Element) columns.item(i);
			if(element.getAttribute("type").equalsIgnoreCase("unknown(2009)")) {
				element.setAttribute("type", "other");
			}
		}
	}
	
	private static void addTypeNameAttribute(Document doc) {
		NodeList columns = doc.getElementsByTagName("column");
		Element element = null;
		//loop for each column
		for(int i=0; i<columns.getLength();i++) {
			element = (Element) columns.item(i);
			if(element.getAttribute("type-name") !=null && element.getAttribute("type-name").isEmpty()) {
				element.setAttribute("type-name", element.getAttribute("type"));
			}
		}
	}

	private static void updateAttributeValueForH2(Document doc) {
		NodeList columns = doc.getElementsByTagName("column");
		Element element = null;
		//loop for each column
		for(int i=0; i<columns.getLength();i++) {
			element = (Element) columns.item(i);
			if(element.getAttribute("type").equalsIgnoreCase("unknown(16)")) {
				element.setAttribute("type", "bit");
			}
		}
	}

}

Class {
	#name : 'DuplicateTest',
	#superclass : 'TestCase',
	#instVars : [
		'analyzer',
		'exampleClass'
	],
	#category : 'LeTest-Runner',
	#package : 'LeTest',
	#tag : 'Runner'
}

{ #category : 'running' }
DuplicateTest >> setUp [

    super setUp.
    analyzer := LeDuplicateDetector new.
    exampleClass := SimilarityExampleTest
]

Class {
	#name : 'LePromptBuilderV2',
	#superclass : 'LePromptBuilder',
	#instVars : [
		'aTestClass'
	],
	#category : 'LeTest-Core',
	#package : 'LeTest',
	#tag : 'Core'
}

{ #category : 'factory' }
LePromptBuilderV2 class >> for: targetClass and: testClass [

	| instance |
	instance := self new.
	instance testClass: testClass.
	instance buildFor: targetClass.
	^instance.
]

{ #category : 'tests' }
LePromptBuilderV2 >> testClass: testClass [
	aTestClass  := testClass 
]

{ #category : 'actions' }
LePromptBuilderV2 >> testSampleTemplate [

	| fileouter sample|
	sample := String streamContents: [ :stream |
		fileouter := FileouterV2 new.
		fileouter addFullClass: aTestClass.
		fileouter fileoutOnStream: stream. ].
	
	sample := sample copyReplaceAll: (aTestClass name) with: 'LLMGenerated', (aTestClass name). 
	^ sample.
]

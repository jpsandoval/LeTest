Class {
	#name : 'LeTestCommand',
	#superclass : 'ClapPharoApplication',
	#category : 'LeTest-CommandLine',
	#package : 'LeTest',
	#tag : 'CommandLine'
}

{ #category : 'command line' }
LeTestCommand class >> letest [
	"The usual Hello-World example, demonstrating a Clap command with a couple features."

	<script>
	<commandline>
	^ (ClapCommandSpec id: #letest)
		  description: 'LeTest Command Line';
		  commandClass: self;
			addHelp;
		  addPositional: #arguments spec: [ :positional |
			  positional
				  description: 'Arguments for LeTest';
				  multiple: true ];
		  yourself
]

{ #category : 'coverage' }
LeTestCommand >> bothCoverageFor: aClassName from: aStFilePath [

	| generatedTest targetClass result manualTest |
	self loadTestClass: aStFilePath.

	generatedTest := Smalltalk classNamed: 'LLMGenerated' , aClassName , 'Test'.
	"generatedTest := self cleanTestSuite: generatedTest."
	manualTest := Smalltalk classNamed: aClassName , 'Test'.
	targetClass := Smalltalk classNamed: aClassName.

	result := LeRunner new coverageFor: targetClass using: {
			          manualTest.
			          generatedTest }.

	result printJSONOn: self context stdout
]

{ #category : 'coverage' }
LeTestCommand >> bothCoverageFor: aClassName from: aStFilePath to: outFilePath [

	| generatedTest targetClass result manualTest outFile|
	self loadTestClass: aStFilePath.

	generatedTest := Smalltalk classNamed: 'LLMGenerated' , aClassName , 'Test'. "generatedTest := self cleanTestSuite: generatedTest."
	manualTest := Smalltalk classNamed: aClassName , 'Test'.
	targetClass := Smalltalk classNamed: aClassName.

	result := LeRunner new coverageFor: targetClass using: {
			          manualTest.
			          generatedTest }.

	outFile := outFilePath asFileReference.

	outFile writeStreamDo: [ :stream |
		result printJSONOn: stream.
	]
]

{ #category : 'mutation' }
LeTestCommand >> bothMutationFor: aClassName from: aStFilePath [

	| generatedTest targetClass result manualTest |
	self loadTestClass: aStFilePath.
	generatedTest := Smalltalk classNamed: 'LLMGenerated' , aClassName , 'Test'.
	"generatedTest := self cleanTestSuite: generatedTest."
	manualTest := Smalltalk classNamed: aClassName , 'Test'.
	targetClass := Smalltalk classNamed: aClassName.

	result := LeRunner new
		          mutationFor: targetClass
		          using: {
				          manualTest.
				          generatedTest }
		          with: self context stdout.

	result printJSONOn: self context stdout
]

{ #category : 'mutation' }
LeTestCommand >> bothMutationFor: aClassName from: aStFilePath to: outFilePath [

	| generatedTest targetClass result manualTest outFile|
	self loadTestClass: aStFilePath.
	generatedTest := Smalltalk classNamed: 'LLMGenerated' , aClassName , 'Test'. "generatedTest := self cleanTestSuite: generatedTest."
	manualTest := Smalltalk classNamed: aClassName , 'Test'.
	targetClass := Smalltalk classNamed: aClassName.
	
	
	outFile := outFilePath asFileReference.

	outFile writeStreamDo: [ :stream |
	result := LeRunner new
		          mutationFor: targetClass
		          using: {
				          manualTest.
				          generatedTest }
		          with: stream.

	result printJSONOn: stream].
]

{ #category : 'execution' }
LeTestCommand >> cleanTestSuite: aTestClass [

	| result suite failingSelectors |
	suite := aTestClass suite.
	result := suite run.
	failingSelectors := result failures , result errors collect: [ :failure | failure selector ].
	failingSelectors do: [ :sel | aTestClass removeSelector: sel ].
	^ aTestClass
]

{ #category : 'execution' }
LeTestCommand >> execute [

	| args |
	self prepareImageAndExit.
	args := self context arguments. "prompt"
	args second = 'gp' ifTrue: [ self generatePromptForClass: args third to: args fourth]. "clean"
	args second = 'cg' ifTrue: [ self generatedCleanFor: args third from: args fourth to: args fifth ]. "minimize"
	args second = 'mg' ifTrue: [ self minimizeGeneratedTestSuite: args third from: args fourth to: args fifth ].
	args second = 'ml' ifTrue: [ self minimizeLocalTestSuite: args third ]. "check"
	args second = 'gcheck' ifTrue: [ self generatedCheckFor: args third from: args fourth to: args fifth ].
	args second = 'mcheck' ifTrue: [ self minimizedCheckFor: args third from: args fourth to: args fifth ].
	args second = 'lcheck' ifTrue: [ self localCheckFor: args third ]. "run"
	args second = 'lr' ifTrue: [ self localRunFor: args third to: args fourth ].
	args second = 'gr' ifTrue: [ self gemeratedRunFor: args third from: args fourth to: args fifth ].
	args second = 'mr' ifTrue: [ self minimizedRunFor: args third from: args fourth to: args fifth ].

	args second = 'lc' ifTrue: [ self localCoverageFor: args third to: args fourth ].
	args second = 'gc' ifTrue: [ self generatedCoverageFor: args third from: args fourth to: args fifth ].
	args second = 'mc' ifTrue: [ self minimizedCoverageFor: args third from: args fourth to: args fifth ].


	args second = 'lm' ifTrue: [ self localMutationFor: args third to: args fourth ].
	args second = 'gm' ifTrue: [ self generatedMutationFor: args third from: args fourth to: args fifth].
	args second = 'mm' ifTrue: [ self minimizedMutationFor: args third from: args fourth to: args fifth ].

	args second = 'bm' ifTrue: [ self bothMutationFor: args third from: args fourth to: args fifth].
	args second = 'bc' ifTrue: [ self bothCoverageFor: args third from: args fourth to: args fifth]
]

{ #category : 'running' }
LeTestCommand >> gemeratedRunFor: aClassName from: aStFilePath [

	| generatedTest targetClass result |
	self loadTestClass: aStFilePath.
	generatedTest := Smalltalk classNamed: 'LLMGenerated' , aClassName , 'Test'.
	"generatedTest := self cleanTestSuite: generatedTest."
	targetClass := Smalltalk classNamed: aClassName.

	result := generatedTest buildSuite run.
	result printOn: self context stdout.
	self context stdout cr.
	result errors printOn: self context stdout.
	self context stdout cr
]

{ #category : 'running' }
LeTestCommand >> gemeratedRunFor: aClassName from: aStFilePath to: outFilePath [

	| outFile generatedTest targetClass result |
	self loadTestClass: aStFilePath.
	generatedTest := Smalltalk classNamed: 'LLMGenerated' , aClassName , 'Test'. "generatedTest := self cleanTestSuite: generatedTest."
	targetClass := Smalltalk classNamed: aClassName.

	result := generatedTest buildSuite run.
	outFile := outFilePath asFileReference.

	outFile writeStreamDo: [ :stream |
	
		result printOn: stream.
		stream cr.
		result errors printOn: stream.
		stream cr.
	].
]

{ #category : 'prompt' }
LeTestCommand >> generatePromptForClass: aClassName [

	| cls builder |
	cls := Smalltalk classNamed: aClassName.
	builder := LePromptBuilder new.
	builder buildFor: cls.
	builder leResult printJSONOn: self context stdout.
]

{ #category : 'prompt' }
LeTestCommand >> generatePromptForClass: aClassName to: outFilePath [

	| cls manualTest targetClass outFile builder txtFile|
	cls := Smalltalk classNamed: aClassName.
	manualTest := Smalltalk classNamed: aClassName , 'Test'.
	targetClass := Smalltalk classNamed: aClassName.

	builder := LePromptBuilderV2 new.
	builder testClass: manualTest.
	builder buildFor: cls.

	outFile := outFilePath asFileReference.
	txtFile := (outFilePath replaceSuffix: '.json' with: '.txt') asFileReference.

	outFile writeStreamDo: [ :stream | builder leResult printJSONOn: stream ].
	txtFile writeStreamDo: [ :stream | stream nextPutAll: builder leResult prompt ].




]

{ #category : 'checking' }
LeTestCommand >> generatedCheckFor: aClassName from: aStFilePath [

	| aTestClass result suite |
	[ aStFilePath asFileReference fileIn ]
		on: Error
		do: [ :e |
				self context stdout
					nextPutAll: 'Compiled Error: ';
					nextPutAll: e printString;
					cr.
				e resume ].
	aTestClass := Smalltalk classNamed: 'LLMGenerated' , aClassName , 'Test'.


	suite := aTestClass suite.
	result := suite run.

	result failures do: [ :failure |
			self context stdout
				nextPutAll: 'Failed: ';
				nextPutAll: failure selector;
				cr ].
	result errors do: [ :failure |
			self context stdout
				nextPutAll: 'Error: ';
				nextPutAll: failure selector;
				cr ]
]

{ #category : 'checking' }
LeTestCommand >> generatedCheckFor: aClassName from: aStFilePath to: outFilePath [

	|outFile aTestClass result suite |
	
	outFile := outFilePath asFileReference.

	outFile writeStreamDo: [ :stream |
	[ aStFilePath asFileReference fileIn ]
		on: Error
		do: [ :e |
				stream
					nextPutAll: 'Error Message: ';
					nextPutAll: e printString; cr;
					nextPutAll: 'Error Trace: '; cr;
					nextPutAll: e stackTraceString; cr. 
				e resume ].
	aTestClass := Smalltalk classNamed: 'LLMGenerated' , aClassName , 'Test'.


	suite := aTestClass suite.
	result := suite run.

	result failures do: [ :failure |
			stream
				nextPutAll: 'Failed: ';
				nextPutAll: failure selector;
				cr ].
	result errors do: [ :failure |
			stream
				nextPutAll: 'Error: ';
				nextPutAll: failure selector;
				cr ].
	].
]

{ #category : 'cleaning' }
LeTestCommand >> generatedCleanFor: aClassName from: aStFilePath [

	| generatedTest fileouter |
	self loadTestClass: aStFilePath.
	generatedTest := Smalltalk classNamed: 'LLMGenerated' , aClassName , 'Test'.
	generatedTest := self cleanTestSuite: generatedTest.

	fileouter := Fileouter new.
	fileouter addFullClass: generatedTest.
	fileouter fileoutOnStream: self context stdout
]

{ #category : 'cleaning' }
LeTestCommand >> generatedCleanFor: aClassName from: aStFilePath to: outFilePath [
	| generatedTest fileouter outFile |
	self loadTestClass: aStFilePath.
	generatedTest := Smalltalk classNamed: 'LLMGenerated' , aClassName , 'Test'.
	generatedTest := self cleanTestSuite: generatedTest.
	
	outFile := outFilePath asFileReference.
	
	outFile writeStreamDo: [ :stream |
		fileouter := Fileouter new.
		fileouter addFullClass: generatedTest.
		fileouter fileoutOnStream: stream.].
]

{ #category : 'coverage' }
LeTestCommand >> generatedCoverageFor: aClassName from: aStFilePath [

	| generatedTest targetClass result |
	self loadTestClass: aStFilePath.
	generatedTest := Smalltalk classNamed: 'LLMGenerated' , aClassName , 'Test'.
	"generatedTest := self cleanTestSuite: generatedTest."
	targetClass := Smalltalk classNamed: aClassName.

	result := LeRunner new coverageFor: targetClass using: { generatedTest }.

	result printJSONOn: self context stdout
]

{ #category : 'coverage' }
LeTestCommand >> generatedCoverageFor: aClassName from: aStFilePath to: outFilePath [

	| generatedTest targetClass result outFile|
	self loadTestClass: aStFilePath.
	generatedTest := Smalltalk classNamed: 'LLMGenerated' , aClassName , 'Test'. "generatedTest := self cleanTestSuite: generatedTest."
	targetClass := Smalltalk classNamed: aClassName.

	result := LeRunner new coverageFor: targetClass using: { generatedTest }.
	
	outFile := outFilePath asFileReference.

	outFile writeStreamDo: [ :stream |
	result printJSONOn: stream].
]

{ #category : 'mutation' }
LeTestCommand >> generatedMutationFor: aClassName from: aStFilePath [

	| generatedTest targetClass result |
	self loadTestClass: aStFilePath.

	generatedTest := Smalltalk classNamed: 'LLMGenerated' , aClassName , 'Test'.
	"generatedTest := self cleanTestSuite: generatedTest."
	targetClass := Smalltalk classNamed: aClassName.

	result := LeRunner new mutationFor: targetClass using: { generatedTest } with: self context stdout.

	result printJSONOn: self context stdout
]

{ #category : 'mutation' }
LeTestCommand >> generatedMutationFor: aClassName from: aStFilePath to: outFilePath [

	| generatedTest targetClass result outFile|
	self loadTestClass: aStFilePath.

	generatedTest := Smalltalk classNamed: 'LLMGenerated' , aClassName , 'Test'. "generatedTest := self cleanTestSuite: generatedTest."
	targetClass := Smalltalk classNamed: aClassName.

	result := LeRunner new mutationFor: targetClass using: { generatedTest } with: self context stdout.

outFile := outFilePath asFileReference.

	outFile writeStreamDo: [ :stream |
	result printJSONOn: stream
].
]

{ #category : 'execution' }
LeTestCommand >> loadTestClass: aSTFilePath [

	[ aSTFilePath asFileReference fileIn ]
    on: Error
    do: [:e | e resume ]
]

{ #category : 'checking' }
LeTestCommand >> localCheckFor: aClassName [ 

	| aTestClass result suite |
	
	aTestClass := Smalltalk classNamed: aClassName , 'Test'.


	suite := aTestClass suite.
	result := suite run.

	result failures do: [ :failure |
			self context stdout
				nextPutAll: 'Failed: ';
				nextPutAll: failure selector;
				cr ].
	result errors do: [ :failure |
			self context stdout
				nextPutAll: 'Error: ';
				nextPutAll: failure selector;
				cr ]
]

{ #category : 'coverage' }
LeTestCommand >> localCoverageFor: aClassName [

	| generatedTest targetClass result |
	generatedTest := Smalltalk classNamed: aClassName , 'Test'.
	targetClass := Smalltalk classNamed: aClassName.

	result := LeRunner new coverageFor: targetClass using: {generatedTest}.

	result printJSONOn: self context stdout
]

{ #category : 'coverage' }
LeTestCommand >> localCoverageFor: aClassName to: outFilePath [

	| generatedTest targetClass result outFile|
	generatedTest := Smalltalk classNamed: aClassName , 'Test'.
	targetClass := Smalltalk classNamed: aClassName.

	result := LeRunner new coverageFor: targetClass using: {generatedTest}.

   outFile := outFilePath asFileReference.

	outFile writeStreamDo: [ :stream |
	result printJSONOn: stream].	
]

{ #category : 'mutation' }
LeTestCommand >> localMutationFor: aClassName [

	| generatedTest targetClass result |
	generatedTest := Smalltalk classNamed: aClassName , 'Test'.
	targetClass := Smalltalk classNamed: aClassName.

	result := LeRunner new mutationFor: targetClass using: { generatedTest } with: self context stdout.

	result printJSONOn: self context stdout
]

{ #category : 'mutation' }
LeTestCommand >> localMutationFor: aClassName to: outFilePath [

	| generatedTest targetClass result outFile|
	generatedTest := Smalltalk classNamed: aClassName , 'Test'.
	targetClass := Smalltalk classNamed: aClassName.

	result := LeRunner new mutationFor: targetClass using: { generatedTest } with: self context stdout.
	
	outFile := outFilePath asFileReference.

	outFile writeStreamDo: [ :stream |
			result printJSONOn: stream.].
]

{ #category : 'running' }
LeTestCommand >> localRunFor: aClassName [

	|result generatedTest |
	generatedTest := Smalltalk classNamed: aClassName , 'Test'.

	result := generatedTest buildSuite run.
	result printOn: self context stdout.
	self context stdout cr.
	result errors printOn: self context stdout.
	self context stdout cr.	
]

{ #category : 'running' }
LeTestCommand >> localRunFor: aClassName to: outFilePath [

	| result generatedTest outFile |
	generatedTest := Smalltalk classNamed: aClassName , 'Test'.

	result := generatedTest buildSuite run.
	outFile := outFilePath asFileReference.

	outFile writeStreamDo: [ :stream |
		result printOn: stream.
		stream cr.
		result errors printOn: stream.
		stream cr.
	].
]

{ #category : 'minimize' }
LeTestCommand >> minimizeGeneratedTestSuite: aClassName from: aStFilePath [

	| generatedTest targetClass copyTestClass fileouter |
	self loadTestClass: aStFilePath.
	generatedTest := Smalltalk classNamed: 'LLMGenerated' , aClassName , 'Test'. "generatedTest := self cleanTestSuite: generatedTest."
	targetClass := Smalltalk classNamed: aClassName.
	copyTestClass := LeMinimize new minimize: generatedTest target: targetClass.
	self context stdout
		cr;
		nextPutAll: '---.---';
		cr.

	fileouter := Fileouter new.
	fileouter addFullClass: copyTestClass.
	fileouter fileoutOnStream: self context stdout
]

{ #category : 'minimize' }
LeTestCommand >> minimizeGeneratedTestSuite: aClassName from: aStFilePath to: outFilePath [

	| generatedTest targetClass copyTestClass fileouter outFile|
	self loadTestClass: aStFilePath.
	generatedTest := Smalltalk classNamed: 'LLMGenerated' , aClassName , 'Test'. "generatedTest := self cleanTestSuite: generatedTest."
	targetClass := Smalltalk classNamed: aClassName.
	copyTestClass := LeMinimize new minimize: generatedTest target: targetClass.

	outFile := outFilePath asFileReference.

	outFile writeStreamDo: [ :stream |
		fileouter := Fileouter new.
		fileouter addFullClass: copyTestClass.
		fileouter fileoutOnStream: stream.
	].
]

{ #category : 'minimize' }
LeTestCommand >> minimizeLocalTestSuite: aClassName [

	| generatedTest targetClass copyTestClass fileouter |
	generatedTest := Smalltalk classNamed: aClassName , 'Test'.
	"generatedTest := self cleanTestSuite: generatedTest."
	targetClass := Smalltalk classNamed: aClassName.
	copyTestClass := LeMinimize new minimize: generatedTest target: targetClass.
	fileouter := Fileouter new.
	fileouter addFullClass: copyTestClass.
	fileouter fileoutOnStream: self context stdout
]

{ #category : 'checking' }
LeTestCommand >> minimizedCheckFor: aClassName from: aStFilePath [

	| aTestClass result suite |
	[ aStFilePath asFileReference fileIn ]
		on: Error
		do: [ :e |
				self context stdout
					nextPutAll: 'Compiled Error: ';
					nextPutAll: e printString;
					cr.
				e resume ].
	aTestClass := Smalltalk classNamed: 'Minimized' , aClassName , 'Test'.


	suite := aTestClass suite.
	result := suite run.

	result failures do: [ :failure |
			self context stdout
				nextPutAll: 'Failed: ';
				nextPutAll: failure selector;
				cr ].
	result errors do: [ :failure |
			self context stdout
				nextPutAll: 'Error: ';
				nextPutAll: failure selector;
				cr ]
]

{ #category : 'checking' }
LeTestCommand >> minimizedCheckFor: aClassName from: aStFilePath to: outFilePath [

	| aTestClass result suite outFile|
	outFile := outFilePath asFileReference.

	outFile writeStreamDo: [ :stream | 
	[ aStFilePath asFileReference fileIn ]
		on: Error
		do: [ :e |
				stream
					nextPutAll: 'Compiled Error: ';
					nextPutAll: e printString;
					cr.
				e resume ].
	aTestClass := Smalltalk classNamed: 'Minimized' , aClassName , 'Test'.


	suite := aTestClass suite.
	result := suite run.

	result failures do: [ :failure |
			stream
				nextPutAll: 'Failed: ';
				nextPutAll: failure selector;
				cr ].
	result errors do: [ :failure |
			stream
				nextPutAll: 'Error: ';
				nextPutAll: failure selector;
				cr ].].
]

{ #category : 'coverage' }
LeTestCommand >> minimizedCoverageFor: aClassName from: aStFilePath [

	| generatedTest targetClass result |
	self loadTestClass: aStFilePath.
	generatedTest := Smalltalk classNamed: 'Minimized' , aClassName , 'Test'.
	"generatedTest := self cleanTestSuite: generatedTest."
	targetClass := Smalltalk classNamed: aClassName.

	result := LeRunner new coverageFor: targetClass using: { generatedTest }.

	result printJSONOn: self context stdout
]

{ #category : 'coverage' }
LeTestCommand >> minimizedCoverageFor: aClassName from: aStFilePath to: outFilePath [

	|outFile generatedTest targetClass result |
	self loadTestClass: aStFilePath.
	generatedTest := Smalltalk classNamed: 'Minimized' , aClassName , 'Test'. "generatedTest := self cleanTestSuite: generatedTest."
	targetClass := Smalltalk classNamed: aClassName.

	result := LeRunner new coverageFor: targetClass using: { generatedTest }.
	outFile := outFilePath asFileReference.

	outFile writeStreamDo: [ :stream |
		result printJSONOn: stream.
	].
]

{ #category : 'mutation' }
LeTestCommand >> minimizedMutationFor: aClassName from: aStFilePath [

	| generatedTest targetClass result |
	self loadTestClass: aStFilePath.

	generatedTest := Smalltalk classNamed: 'Minimized' , aClassName , 'Test'.
	"generatedTest := self cleanTestSuite: generatedTest."
	targetClass := Smalltalk classNamed: aClassName.

	result := LeRunner new mutationFor: targetClass using: { generatedTest } with: self context stdout.

	result printJSONOn: self context stdout
]

{ #category : 'mutation' }
LeTestCommand >> minimizedMutationFor: aClassName from: aStFilePath to: outFilePath [

	| generatedTest targetClass result outFile |
	self loadTestClass: aStFilePath.

	generatedTest := Smalltalk classNamed: 'Minimized' , aClassName , 'Test'. "generatedTest := self cleanTestSuite: generatedTest."
	targetClass := Smalltalk classNamed: aClassName.

	outFile := outFilePath asFileReference.

	outFile writeStreamDo: [ :stream | 
		result := LeRunner new mutationFor: targetClass using: { generatedTest } with: stream.

		result printJSONOn: stream ]
]

{ #category : 'running' }
LeTestCommand >> minimizedRunFor: aClassName from: aStFilePath [

	| generatedTest targetClass result |
	self loadTestClass: aStFilePath.
	generatedTest := Smalltalk classNamed: 'Minimized' , aClassName , 'Test'.
	"generatedTest := self cleanTestSuite: generatedTest."
	targetClass := Smalltalk classNamed: aClassName.

	result := generatedTest buildSuite run.
	result printOn: self context stdout.
	self context stdout cr.
	result errors printOn: self context stdout.
	self context stdout cr
]

{ #category : 'running' }
LeTestCommand >> minimizedRunFor: aClassName from: aStFilePath to: outFilePath [

	|outFile generatedTest targetClass result |
	self loadTestClass: aStFilePath.
	generatedTest := Smalltalk classNamed: 'Minimized' , aClassName , 'Test'. "generatedTest := self cleanTestSuite: generatedTest."
	targetClass := Smalltalk classNamed: aClassName.

	result := generatedTest buildSuite run.
	outFile := outFilePath asFileReference.

	outFile writeStreamDo: [ :stream |
	result printOn: stream.
	stream cr.
	result errors printOn: stream.
	stream cr.].
]

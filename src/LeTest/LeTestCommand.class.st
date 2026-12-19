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

{ #category : 'checking' }
LeTestCommand >> check: aTestCase on: stream [

        [ aTestCase runCaseManaged ]
                on: TestFailure, Error
                do: [ :e |
                        stream
                                nextPutAll: ((e isKindOf: TestFailure) ifTrue: [ 'Failed: ' ] ifFalse: [ 'Error: ' ]);
                                nextPutAll: aTestCase selector; cr;
                                nextPutAll: 'Reason: '; nextPutAll: e description; cr.
                        e return ]
]

{ #category : 'execution' }
LeTestCommand >> cleanTestSuite: aTestClass [

	|fails |
	fails := OrderedCollection new.
	aTestClass buildSuiteFromLocalSelectors tests
		do: [ :test |
				[ test runCaseManaged ]
					on: TestFailure , Error
					do: [ :e |
							fails add: test selector.
							e return ] ].
	fails do: [ :sel | aTestClass removeSelector: sel ].
	^ aTestClass
]

{ #category : 'execution' }
LeTestCommand >> execute [

	| args |
	self prepareImageAndExit.
	args := self context arguments. "prompt"
	args second = 'gp' ifTrue: [ self generatePromptForClass: args third to: args fourth ]. "clean"
	args second = 'cg' ifTrue: [ self generatedCleanFor: args third from: args fourth to: args fifth ]. "minimize"
	args second = 'mg' ifTrue: [ self minimizeGeneratedTestSuite: args third from: args fourth to: args fifth ].
	args second = 'ml' ifTrue: [ self minimizeLocalTestSuite: args third ]. "check"
	args second = 'gcheck' ifTrue: [ self generatedCheckFor: args third from: args fourth to: args fifth ].
	args second = 'mcheck' ifTrue: [ self minimizedCheckFor: args third from: args fourth to: args fifth ].
	args second = 'lcheck' ifTrue: [ self localCheckFor: args third to: args fourth ]. "run"
	args second = 'lr' ifTrue: [ self localRunFor: args third to: args fourth ].
	args second = 'gr' ifTrue: [ self gemeratedRunFor: args third from: args fourth to: args fifth ].
	args second = 'mr' ifTrue: [ self minimizedRunFor: args third from: args fourth to: args fifth ].

	args second = 'lc' ifTrue: [ self localCoverageFor: args third to: args fourth ].
	args second = 'gc' ifTrue: [ self generatedCoverageFor: args third from: args fourth to: args fifth ].
	args second = 'mc' ifTrue: [ self minimizedCoverageFor: args third from: args fourth to: args fifth ].


	args second = 'lm' ifTrue: [ self localMutationFor: args third to: args fourth ].
	args second = 'gm' ifTrue: [ self generatedMutationFor: args third from: args fourth to: args fifth ].
	args second = 'mm' ifTrue: [ self minimizedMutationFor: args third from: args fourth to: args fifth ].

	args second = 'bm' ifTrue: [ self bothMutationFor: args third from: args fourth to: args fifth ].
	args second = 'bc' ifTrue: [ self bothCoverageFor: args third from: args fourth to: args fifth ]
]

{ #category : 'running' }
LeTestCommand >> gemeratedRunFor: aClassName from: aStFilePath to: outFilePath [

	| outFile generatedTest targetClass result |
	self loadTestClass: aStFilePath.
	generatedTest := Smalltalk classNamed: 'LLMGenerated' , aClassName , 'Test'. "generatedTest := self cleanTestSuite: generatedTest."
	targetClass := Smalltalk classNamed: aClassName.

	result := generatedTest buildSuiteFromLocalSelectors run.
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
LeTestCommand >> generatedCheckFor: aClassName from: aStFilePath to: outFilePath [

	|outFile aTestClass|
	
	outFile := outFilePath asFileReference.

	outFile writeStreamDo: [ :stream |
	[ aStFilePath asFileReference fileIn ]
		on: Error
		do: [ :e |
				stream
					nextPutAll: 'Error Message: ';
					nextPutAll: e printString; cr.
				e resume ].
	aTestClass := Smalltalk classNamed: 'LLMGenerated' , aClassName , 'Test'.

	aTestClass ifNil: [ ^ self ].     "la clase no cargó: ya quedaron los Error Message"

   aTestClass buildSuiteFromLocalSelectors tests do: [ :test |
                        self check: test on: stream.
                        stream flush ] ]
]

{ #category : 'cleaning' }
LeTestCommand >> generatedCleanFor: aClassName from: aStFilePath to: outFilePath [

        | before newClasses generatedTest fileouter outFile |
        before := Smalltalk globals allClasses asIdentitySet.
        self loadTestClass: aStFilePath.
        "clases creadas por el fileIn (test + mocks), antes de correr los tests"
        newClasses := Smalltalk globals allClasses reject: [ :c | before includes: c ].

        generatedTest := Smalltalk classNamed: 'LLMGenerated' , aClassName , 'Test'.
        generatedTest := self cleanTestSuite: generatedTest.
        "superclases primero, por si un mock hereda de otro mock"
        newClasses := newClasses asSortedCollection: [ :a :b |
                a allSuperclasses size <= b allSuperclasses size ].

        outFile := outFilePath asFileReference.
        outFile writeStreamDo: [ :stream |
                fileouter := Fileouter new.
                newClasses do: [ :c | fileouter addFullClass: c ].
                fileouter fileoutOnStream: stream ]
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
LeTestCommand >> localCheckFor: aClassName to: outFilePath [

	| aTestClass outFile |
	aTestClass := Smalltalk classNamed: aClassName , 'Test'.

	outFile := outFilePath asFileReference.
	outFile writeStreamDo: [ :stream |
			[
				aTestClass buildSuiteFromLocalSelectors tests do: [ :test |
						self check: test on: stream.
						stream flush ] ] ]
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
LeTestCommand >> localRunFor: aClassName to: outFilePath [

	| result generatedTest outFile |
	generatedTest := Smalltalk classNamed: aClassName , 'Test'.

	result := generatedTest buildSuiteFromLocalSelectors run.
	outFile := outFilePath asFileReference.

	outFile writeStreamDo: [ :stream |
		result printOn: stream.
		stream cr.
		result errors printOn: stream.
		stream cr.
	].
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
LeTestCommand >> minimizedCheckFor: aClassName from: aStFilePath to: outFilePath [

	| aTestClass outFile |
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
			
			aTestClass ifNil: [ ^ self ]. "la clase no cargó: ya quedaron los Error Message"

			aTestClass buildSuiteFromLocalSelectors tests do: [ :test |
					self check: test on: stream.
					stream flush ]
	]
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
LeTestCommand >> minimizedRunFor: aClassName from: aStFilePath to: outFilePath [

	|outFile generatedTest targetClass result |
	self loadTestClass: aStFilePath.
	generatedTest := Smalltalk classNamed: 'Minimized' , aClassName , 'Test'. "generatedTest := self cleanTestSuite: generatedTest."
	targetClass := Smalltalk classNamed: aClassName.

	result := generatedTest buildSuiteFromLocalSelectors run.
	outFile := outFilePath asFileReference.

	outFile writeStreamDo: [ :stream |
	result printOn: stream.
	stream cr.
	result errors printOn: stream.
	stream cr.].
]

Class {
	#name : 'SimilarityExampleTest',
	#superclass : 'TestCase',
	#category : 'LeTest-Runner',
	#package : 'LeTest',
	#tag : 'Runner'
}

{ #category : 'tests' }
SimilarityExampleTest >> testCloneA [

    | collection |
    collection := OrderedCollection new.
    collection add: 10.
    self assert: collection size equals: 1.
    self assert: collection first equals: 10.
]

{ #category : 'tests' }
SimilarityExampleTest >> testCloneB [

    | collection |
    collection := OrderedCollection new.
    collection add: 10.
    self assert: collection size equals: 1.
    self assert: collection first equals: 10.
]

{ #category : 'tests' }
SimilarityExampleTest >> testDifferentA [

    self assert: 'Pharo' reversed equals: 'orahP'.
]

{ #category : 'tests' }
SimilarityExampleTest >> testDifferentB [

    self assert: 5 factorial equals: 120.
]

{ #category : 'tests' }
SimilarityExampleTest >> testSimilarA [

    | collection |
    collection := OrderedCollection new.
    collection add: 20.
    self assert: collection size equals: 1.
    self assert: collection first equals: 20.
]

{ #category : 'tests' }
SimilarityExampleTest >> testSimilarB [

    | collection |
    collection := OrderedCollection new.
    collection add: 30.
    self assert: collection size equals: 1.
    self assert: collection first equals: 30.
]
